"""
vc2asm.py - PSX Face Animation Generator
Captura expressoes faciais e gera ASM com animacao por frames

Baseado em PSXSPX Specifications:
- GPU Render Polygon Commands (p.5)
- GPU Memory Transfer Commands (p.8)
- GPU I/O Ports (p.3-4)
- DMA Channels (p.38)
"""

import os
import sys
import time
import warnings
from dataclasses import dataclass, field
from typing import List, Dict, Tuple, Optional

# Silenciar warnings do MediaPipe/TensorFlow
os.environ['TF_CPP_MIN_LOG_LEVEL'] = '3'
os.environ['GLOG_minloglevel'] = '3'
warnings.filterwarnings('ignore')

import cv2
import numpy as np
import mediapipe as mp

# ============================================================
# CONSTANTES PSX
# ============================================================
PSX_SCREEN_WIDTH = 320
PSX_SCREEN_HEIGHT = 240

PSX_DRAW_X1, PSX_DRAW_Y1 = 0, 0
PSX_DRAW_X2, PSX_DRAW_Y2 = 319, 239

# Cores no formato PSX: 0x00BBGGRR
PSX_COLOR_SKIN       = 0x0099CCFF
PSX_COLOR_SKIN_DARK  = 0x007799DD
PSX_COLOR_DARK       = 0x00202020
PSX_COLOR_WHITE      = 0x00FFFFFF
PSX_COLOR_BLACK      = 0x00000000
PSX_COLOR_RED        = 0x000000FF
PSX_COLOR_RED_DARK   = 0x000000AA
PSX_COLOR_HAIR       = 0x00302020
PSX_COLOR_BROWS      = 0x00403020

# Caminho de saida do EXE (relativo a raiz do drive atual)
PSX_RELPSX_DIR = "\\RelPSX"
PSX_EXE_NAME   = "FaceAnim.exe"


# ============================================================
# ESTRUTURAS DE DADOS
# ============================================================
@dataclass
class PSXVertex:
    x: int
    y: int

    def to_word(self) -> int:
        x_m = self.x & 0x7FF
        y_m = self.y & 0x7FF
        return (y_m << 16) | x_m

    def __str__(self):
        return f"({self.x},{self.y})"


@dataclass
class PSXPolygon:
    command: int
    color: int
    vertices: List[PSXVertex]
    tag: str = ""

    def to_words(self) -> List[int]:
        cmd_word = (self.command << 24) | (self.color & 0x00FFFFFF)
        words = [cmd_word]
        for v in self.vertices:
            words.append(v.to_word())
        return words

    def asm_comment(self) -> str:
        v_str = ", ".join(str(v) for v in self.vertices)
        return f"{self.tag} cmd=0x{self.command:02X} cor=0x{self.color:06X} verts=[{v_str}]"


@dataclass
class PSXFrame:
    polygons: List[PSXPolygon]
    duration: int = 4
    tag: str = "frame"

    def total_words(self) -> int:
        return sum(len(p.to_words()) for p in self.polygons)


# ============================================================
# DETECTOR DE LANDMARKS
# ============================================================
class FaceLandmarkDetector:
    FACE_OVAL = [10, 338, 297, 332, 284, 251, 389, 356, 454, 323, 361, 288,
                 397, 365, 379, 378, 400, 377, 152, 148, 176, 149, 150, 136,
                 172, 58, 132, 93, 234, 127, 162, 21, 54, 103, 67, 109]

    LEFT_EYE  = [33, 7, 163, 144, 145, 153, 154, 155, 133]
    RIGHT_EYE = [362, 382, 381, 380, 374, 373, 390, 249, 263]

    LEFT_BROW  = [70, 63, 105, 66, 107, 55, 65, 52, 53, 46]
    RIGHT_BROW = [300, 293, 334, 296, 336, 285, 295, 282, 283, 276]

    LIPS_OUTER = [61, 146, 91, 181, 84, 17, 314, 405, 321, 375, 291, 409,
                  270, 269, 267, 0, 37, 39, 40, 185]

    NOSE = [1, 2, 98, 327, 168, 6, 197, 195, 5, 4, 19, 94]

    def __init__(self):
        self.mp_face_mesh = mp.solutions.face_mesh
        self.face_mesh = self.mp_face_mesh.FaceMesh(
            max_num_faces=1,
            refine_landmarks=True,
            min_detection_confidence=0.5,
            min_tracking_confidence=0.5
        )

    def detect(self, frame_bgr: np.ndarray) -> Optional[Dict[int, Tuple[int, int]]]:
        h, w = frame_bgr.shape[:2]
        rgb = cv2.cvtColor(frame_bgr, cv2.COLOR_BGR2RGB)
        results = self.face_mesh.process(rgb)

        if not results.multi_face_landmarks:
            return None

        lm = results.multi_face_landmarks[0]
        out = {}
        for idx, p in enumerate(lm.landmark):
            x = int(p.x * PSX_SCREEN_WIDTH)
            y = int(p.y * PSX_SCREEN_HEIGHT)
            x = max(PSX_DRAW_X1, min(PSX_DRAW_X2, x))
            y = max(PSX_DRAW_Y1, min(PSX_DRAW_Y2, y))
            out[idx] = (x, y)
        return out


# ============================================================
# CONSTRUTOR DE MALHA FACIAL
# ============================================================
class PSXFaceMeshBuilder:

    def _v(self, lm, idx) -> PSXVertex:
        x, y = lm[idx]
        return PSXVertex(x, y)

    def _centroid(self, lm, indices) -> PSXVertex:
        xs = [lm[i][0] for i in indices]
        ys = [lm[i][1] for i in indices]
        return PSXVertex(sum(xs) // len(xs), sum(ys) // len(ys))

    def _fan_triangles(self, center, ring_indices, lm, color, tag):
        polys = []
        n = len(ring_indices)
        for i in range(n):
            v1 = self._v(lm, ring_indices[i])
            v2 = self._v(lm, ring_indices[(i + 1) % n])
            area = abs((v1.x - center.x) * (v2.y - center.y) -
                       (v2.x - center.x) * (v1.y - center.y))
            if area < 2:
                continue
            polys.append(PSXPolygon(
                command=0x20, color=color,
                vertices=[center, v1, v2], tag=f"{tag}[{i}]"
            ))
        return polys

    def build_face(self, lm) -> List[PSXPolygon]:
        polys = []

        # 1) Rosto
        face_center = self._centroid(lm, [1, 4, 5, 6, 168, 197, 195])
        polys += self._fan_triangles(
            face_center, FaceLandmarkDetector.FACE_OVAL,
            lm, PSX_COLOR_SKIN, "face"
        )

        # 2) Olhos
        for eye_idx, eye_name in [
            (FaceLandmarkDetector.LEFT_EYE, "eyeL"),
            (FaceLandmarkDetector.RIGHT_EYE, "eyeR"),
        ]:
            eye_center = self._centroid(lm, eye_idx)
            polys += self._fan_triangles(
                eye_center, eye_idx, lm, PSX_COLOR_WHITE, eye_name
            )

        # 3) Sobrancelhas
        for brow_idx, brow_name in [
            (FaceLandmarkDetector.LEFT_BROW, "browL"),
            (FaceLandmarkDetector.RIGHT_BROW, "browR"),
        ]:
            brow_center = self._centroid(lm, brow_idx)
            polys += self._fan_triangles(
                brow_center, brow_idx, lm, PSX_COLOR_BROWS, brow_name
            )

        # 4) Nariz
        nose_center = self._v(lm, 4)
        for i in range(len(FaceLandmarkDetector.NOSE) - 1):
            v1 = self._v(lm, FaceLandmarkDetector.NOSE[i])
            v2 = self._v(lm, FaceLandmarkDetector.NOSE[i + 1])
            polys.append(PSXPolygon(
                command=0x20, color=PSX_COLOR_SKIN_DARK,
                vertices=[nose_center, v1, v2], tag=f"nose[{i}]"
            ))

        # 5) Boca
        lips = FaceLandmarkDetector.LIPS_OUTER
        mouth_center = self._v(lm, 13)
        for i in range(len(lips) - 1):
            v1 = self._v(lm, lips[i])
            v2 = self._v(lm, lips[i + 1])
            polys.append(PSXPolygon(
                command=0x20, color=PSX_COLOR_RED,
                vertices=[mouth_center, v1, v2], tag=f"mouth[{i}]"
            ))

        return polys


# ============================================================
# GERADOR DE ASM
# ============================================================
class PSXAsmGenerator:

    def __init__(self):
        self.lines = []

    def _e(self, s=""):
        self.lines.append(s)

    def _e_section(self, title):
        self._e()
        self._e("; " + "=" * 58)
        self._e(f"; {title}")
        self._e("; " + "=" * 58)
        self._e()

    def _emit_header(self, exe_path="\\RelPSX\\FaceAnim.exe"):
        self._e("; " + "=" * 58)
        self._e("; PSX Face Animator - Gerado por vc2asm.py")
        self._e("; " + "=" * 58)
        self._e()
        self._e(".psx")
        self._e(f'.create "{exe_path}", 0x80010000-0x800')
        self._e()
        self._e(".org 0x80010000-0x800")
        self._e()
        self._e('    .db "PS-X EXE"')
        self._e("    .dw 0")
        self._e("    .dw 0")
        self._e("    .dw 0x80010000")
        self._e("    .dw 0")
        self._e("    .dw 0x80010000")
        self._e("    .dw ProgramEnd-ProgramStart")
        self._e("    .dw 0")
        self._e("    .dw 0")
        self._e("    .dw 0x801FFF00")
        self._e("    .dw 0")
        self._e("    .dw 0")
        self._e("    .dw 0")
        self._e()
        self._e(".org 0x80010000")
        self._e()
        self._e("ProgramStart:")

    def _emit_gpu_init(self):
        self._e_section("INICIALIZACAO DA GPU")
        self._e("    lui     t3, 0x1F80")
        self._e("    li      sp, 0x801FFF00")
        self._e()
        self._e("    li      t0, 0x00000000")
        self._e("    sw      t0, 0x1814(t3)")
        self._e("    li      t0, 0x03000000")
        self._e("    sw      t0, 0x1814(t3)")
        self._e("    li      t0, 0x08000001")
        self._e("    sw      t0, 0x1814(t3)")
        self._e("    li      t0, 0x06C60260")
        self._e("    sw      t0, 0x1814(t3)")
        self._e("    li      t0, 0x07042018")
        self._e("    sw      t0, 0x1814(t3)")
        self._e("    li      t0, 0xE3000000")
        self._e("    sw      t0, 0x1810(t3)")
        self._e("    li      t0, 0xE403BD3F")
        self._e("    sw      t0, 0x1810(t3)")
        self._e("    li      t0, 0xE5000000")
        self._e("    sw      t0, 0x1810(t3)")
        self._e("    li      t0, 0xE6000000")
        self._e("    sw      t0, 0x1810(t3)")

    def _emit_clear_screen(self):
        self._e_section("SUB: ClearScreen")
        self._e("ClearScreen:")
        self._e("    li      t0, 0x02000000")
        self._e("    sw      t0, 0x1810(t3)")
        self._e("    li      t0, 0x00000000")
        self._e("    sw      t0, 0x1810(t3)")
        self._e("    li      t0, 0x00F00140")
        self._e("    sw      t0, 0x1810(t3)")
        self._e("    jr      ra")
        self._e("    nop")

    def _emit_wait_gpu(self):
        self._e_section("SUB: WaitGPU")
        self._e("WaitGPU:")
        self._e("    lui     t1, 0x0400")
        self._e("WaitGPU_Lop:")
        self._e("    lw      t0, 0x1814(t3)")
        self._e("    and     t0, t0, t1")
        self._e("    beqz    t0, WaitGPU_Lop")
        self._e("    nop")
        self._e("    jr      ra")
        self._e("    nop")

    def _emit_render_frame(self):
        self._e_section("SUB: RenderFrame - a0 = ptr words")
        self._e("RenderFrame:")
        self._e("    addiu   sp, sp, -8")
        self._e("    sw      ra, 0(sp)")
        self._e("    sw      s0, 4(sp)")
        self._e("    move    s0, a0")
        self._e("    jal     ClearScreen")
        self._e("    nop")
        self._e("RenderLoop:")
        self._e("    lw      t0, 0(s0)")
        self._e("    addiu   s0, s0, 4")
        self._e("    li      t1, 0xFFFFFFFF")
        self._e("    beq     t0, t1, RenderDone")
        self._e("    nop")
        self._e("    jal     WaitGPU")
        self._e("    nop")
        self._e("    sw      t0, 0x1810(t3)")
        self._e("    j       RenderLoop")
        self._e("    nop")
        self._e("RenderDone:")
        self._e("    lw      ra, 0(sp)")
        self._e("    lw      s0, 4(sp)")
        self._e("    addiu   sp, sp, 8")
        self._e("    jr      ra")
        self._e("    nop")

    def _emit_delay(self):
        self._e_section("SUB: Delay - a0 = iteracoes")
        self._e("Delay:")
        self._e("DelayLoop:")
        self._e("    addiu   a0, a0, -1")
        self._e("    bgtz    a0, DelayLoop")
        self._e("    nop")
        self._e("    jr      ra")
        self._e("    nop")

    def _emit_main_loop(self, num_frames):
        self._e_section("LOOP PRINCIPAL - anima entre frames")
        self._e("MainLoop:")
        self._e("    li      s0, 0")
        self._e("MainFrame:")
        self._e("    la      t1, FrameTable")
        self._e("    sll     t2, s0, 2")
        self._e("    addu    t1, t1, t2")
        self._e("    lw      s1, 0(t1)")
        self._e("    beqz    s1, MainRestart")
        self._e("    nop")
        self._e("    move    a0, s1")
        self._e("    jal     RenderFrame")
        self._e("    nop")
        self._e("    li      a0, 0x00100000")
        self._e("    jal     Delay")
        self._e("    nop")
        self._e("    addiu   s0, s0, 1")
        self._e("    j       MainFrame")
        self._e("    nop")
        self._e("MainRestart:")
        self._e("    j       MainLoop")
        self._e("    nop")

    def _emit_frame_data(self, frames):
        self._e_section("DADOS DOS FRAMES")
        self._e("    .align 4")
        self._e()
        self._e("FrameTable:")
        for i, _ in enumerate(frames):
            self._e(f"    .dw Frame{i}_Data")
        self._e("    .dw 0")
        self._e()
        for i, frame in enumerate(frames):
            self._e(f"; ---- Frame {i} ({frame.tag}, {len(frame.polygons)} polys) ----")
            self._e(f"Frame{i}_Data:")
            for poly in frame.polygons:
                self._e(f"    ; {poly.asm_comment()}")
                for w in poly.to_words():
                    self._e(f"    .dw 0x{w:08X}")
            self._e("    .dw 0xFFFFFFFF")
            self._e()

    def generate(self, frames, exe_path="\\RelPSX\\FaceAnim.exe"):
        self.lines = []
        self._emit_header(exe_path)
        self._emit_gpu_init()
        self._emit_clear_screen()
        self._emit_wait_gpu()
        self._emit_render_frame()
        self._emit_delay()
        self._emit_main_loop(len(frames))
        self._emit_frame_data(frames)
        self._e()
        self._e("ProgramEnd:")
        return "\n".join(self.lines)


# ============================================================
# PIPELINE PRINCIPAL
# ============================================================
class PSXFacePipeline:

    def __init__(self):
        self.detector = FaceLandmarkDetector()
        self.builder = PSXFaceMeshBuilder()
        self.generator = PSXAsmGenerator()
        self.recorded_frames = []

    def capture_frame(self, bgr):
        lm = self.detector.detect(bgr)
        if lm is None:
            return None
        return self.builder.build_face(lm)

    def add_recorded_frame(self, polys, tag=""):
        self.recorded_frames.append(PSXFrame(
            polygons=polys,
            tag=tag or f"rec{len(self.recorded_frames)}"
        ))

    def export_asm(self, filename="face_anim.asm",
                   exe_path="\\RelPSX\\FaceAnim.exe"):
        """
        Gera o ASM e cria o diretorio \\RelPSX na raiz do drive atual
        (ex: D:\\RelPSX\\) caso ele ainda nao exista.
        """
        if not self.recorded_frames:
            print("[AVISO] Nenhum frame gravado. Use 'S' durante a captura.")
            return

        # ---- 1) Gera o conteudo ASM ----
        asm = self.generator.generate(self.recorded_frames, exe_path)

        # ---- 2) Remove acentos (a22i nao gosta de UTF-8) ----
        asm = (asm.replace("ç", "c").replace("ă", "a")
                  .replace("ő", "o").replace("ę", "e")
                  .replace("Ç", "C").replace("Ă", "A")
                  .replace("é", "e").replace("á", "a")
                  .replace("í", "i").replace("ó", "o")
                  .replace("ú", "u").replace("ã", "a")
                  .replace("õ", "o").replace("â", "a")
                  .replace("ê", "e").replace("ô", "o"))

        # ---- 3) Escreve o .asm na pasta atual ----
        with open(filename, "w", encoding="ascii", errors="replace") as f:
            f.write(asm)

        # ---- 4) Cria a pasta de destino do EXE (\\RelPSX na raiz) ----
        #      O caminho vem do ASM (ex: "\\RelPSX\\FaceAnim.exe")
        #      Vamos detectar o drive atual (onde o .py foi executado)
        drive = os.path.splitdrive(os.getcwd())[0]  # ex: "D:"
        if not drive:
            drive = "C:"  # fallback

        # Extrai o diretorio do exe_path
        exe_dir_rel = os.path.dirname(exe_path)  # "\\RelPSX"
        exe_dir_abs = drive + exe_dir_rel        # "D:\\RelPSX"

        if not os.path.isdir(exe_dir_abs):
            try:
                os.makedirs(exe_dir_abs, exist_ok=True)
                print(f"[OK] Pasta criada: {exe_dir_abs}")
            except Exception as e:
                print(f"[AVISO] Nao foi possivel criar {exe_dir_abs}: {e}")

        # ---- 5) Relatorio ----
        total_polys = sum(len(fr.polygons) for fr in self.recorded_frames)
        print(f"[OK] ASM exportado: {filename}")
        print(f"     Frames   : {len(self.recorded_frames)}")
        print(f"     Poligonos: {total_polys}")
        print(f"     Tamanho  : {len(asm)} bytes")
        print(f"     EXE alvo : {exe_dir_abs}\\{os.path.basename(exe_path)}")


# ============================================================
# PROGRAMA PRINCIPAL
# ============================================================
def main():
    pipeline = PSXFacePipeline()

    cap = cv2.VideoCapture(0)
    if not cap.isOpened():
        print("[ERRO] Nao foi possivel abrir a webcam.")
        sys.exit(1)

    print("=" * 60)
    print("  PSX Face Animator")
    print("=" * 60)
    print("  [S]  Grava o frame atual")
    print("  [A]  Auto-gravacao ON/OFF")
    print("  [C]  Limpa frames")
    print("  [E]  Exporta ASM (face_anim.asm)")
    print("  [Q]  Sai")
    print("=" * 60)

    auto_record = False
    last_record_time = 0.0

    while True:
        ret, frame = cap.read()
        if not ret:
            break

        frame = cv2.flip(frame, 1)
        landmarks = pipeline.detector.detect(frame)

        display = frame.copy()
        if landmarks:
            for idx, (x, y) in landmarks.items():
                fx = int(x * frame.shape[1] / PSX_SCREEN_WIDTH)
                fy = int(y * frame.shape[0] / PSX_SCREEN_HEIGHT)
                cv2.circle(display, (fx, fy), 1, (0, 255, 0), -1)
            status = "FACE OK"
            color = (0, 255, 0)
        else:
            status = "SEM FACE"
            color = (0, 0, 255)

        cv2.putText(display, status, (10, 30),
                    cv2.FONT_HERSHEY_SIMPLEX, 0.7, color, 2)
        cv2.putText(display, f"Frames: {len(pipeline.recorded_frames)}",
                    (10, 60), cv2.FONT_HERSHEY_SIMPLEX, 0.7, (255, 255, 0), 2)
        if auto_record:
            cv2.putText(display, "AUTO-REC ON", (10, 90),
                        cv2.FONT_HERSHEY_SIMPLEX, 0.7, (0, 255, 255), 2)

        cv2.imshow("PSX Face Animator", display)

        key = cv2.waitKey(1) & 0xFF

        if key == ord('q'):
            break
        elif key == ord('s'):
            polys = pipeline.capture_frame(frame)
            if polys:
                pipeline.add_recorded_frame(polys)
                print(f"[REC] Frame {len(pipeline.recorded_frames)} ({len(polys)} polys)")
            else:
                print("[REC] Nenhuma face detectada.")
        elif key == ord('a'):
            auto_record = not auto_record
            print(f"[AUTO] {'ON' if auto_record else 'OFF'}")
        elif key == ord('c'):
            pipeline.recorded_frames.clear()
            print("[CLR] Frames apagados.")
        elif key == ord('e'):
            pipeline.export_asm("face_anim.asm", "\\RelPSX\\FaceAnim.exe")

        if auto_record and landmarks:
            now = time.time()
            if now - last_record_time >= 0.2:
                polys = pipeline.builder.build_face(landmarks)
                pipeline.add_recorded_frame(
                    polys, tag=f"auto{len(pipeline.recorded_frames)}"
                )
                last_record_time = now
                print(f"[AUTO] Frame {len(pipeline.recorded_frames)} gravado.")

    cap.release()
    cv2.destroyAllWindows()


if __name__ == "__main__":
    main()