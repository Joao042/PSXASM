"""
vc2asm.py - PSX Face Animation Generator
Captura expressões faciais e gera ASM com animação por frames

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
PSX_COLOR_SKIN       = 0x0099CCFF   # Pele clara
PSX_COLOR_SKIN_DARK  = 0x007799DD   # Pele sombreada
PSX_COLOR_DARK       = 0x00202020   # Contorno escuro
PSX_COLOR_WHITE      = 0x00FFFFFF   # Branco (olhos)
PSX_COLOR_BLACK      = 0x00000000   # Preto
PSX_COLOR_RED        = 0x000000FF   # Vermelho (boca)
PSX_COLOR_RED_DARK   = 0x000000AA   # Vermelho escuro
PSX_COLOR_HAIR       = 0x00302020   # Cabelo (marrom escuro)
PSX_COLOR_BROWS      = 0x00403020   # Sobrancelhas

# ============================================================
# ESTRUTURAS DE DADOS
# ============================================================
@dataclass
class PSXVertex:
    """Vértice PSX (11 bits signed X, 11 bits signed Y)"""
    x: int
    y: int

    def to_word(self) -> int:
        """Formato PSX: YyyyXxxh (Y nos bits 16-26, X nos bits 0-10)"""
        x_m = self.x & 0x7FF
        y_m = self.y & 0x7FF
        return (y_m << 16) | x_m

    def __str__(self):
        return f"({self.x},{self.y})"


@dataclass
class PSXPolygon:
    """Polígono PSX: comando + cor + vértices"""
    command: int          # 0x20 (tri), 0x28 (quad), 0x30 (tri shaded), 0x38 (quad shaded)
    color: int            # RGB 24-bit (0x00BBGGRR)
    vertices: List[PSXVertex]
    tag: str = ""         # Nome/identificador para comentário no ASM

    def to_words(self) -> List[int]:
        """Retorna lista de words no formato GP0"""
        cmd_word = (self.command << 24) | (self.color & 0x00FFFFFF)
        words = [cmd_word]
        for v in self.vertices:
            words.append(v.to_word())
        return words

    def asm_comment(self) -> str:
        """Comentário descritivo para o ASM"""
        v_str = ", ".join(str(v) for v in self.vertices)
        return f"{self.tag} cmd=0x{self.command:02X} cor=0x{self.color:06X} verts=[{v_str}]"


@dataclass
class PSXFrame:
    """Um frame da animação (conjunto de polígonos)"""
    polygons: List[PSXPolygon]
    duration: int = 4  # Quantos vblanks este frame dura
    tag: str = "frame"

    def total_words(self) -> int:
        return sum(len(p.to_words()) for p in self.polygons)


# ============================================================
# DETECTOR DE LANDMARKS (MediaPipe FaceMesh)
# ============================================================
class FaceLandmarkDetector:
    """Wrapper do MediaPipe FaceMesh"""

    # Subconjuntos de landmarks para desenho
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
        """Retorna dicionário {idx: (x_psx, y_psx)} ou None"""
        h, w = frame_bgr.shape[:2]
        rgb = cv2.cvtColor(frame_bgr, cv2.COLOR_BGR2RGB)
        results = self.face_mesh.process(rgb)

        if not results.multi_face_landmarks:
            return None

        lm = results.multi_face_landmarks[0]
        out = {}
        for idx, p in enumerate(lm.landmark):
            # MediaPipe: x,y normalizados [0,1]; PSX: 320x240
            x = int(p.x * PSX_SCREEN_WIDTH)
            y = int(p.y * PSX_SCREEN_HEIGHT)
            # Clamp à área de desenho (evita polígonos fora da tela)
            x = max(PSX_DRAW_X1, min(PSX_DRAW_X2, x))
            y = max(PSX_DRAW_Y1, min(PSX_DRAW_Y2, y))
            out[idx] = (x, y)
        return out


# ============================================================
# CONSTRUTOR DE MALHA FACIAL (landmarks → polígonos)
# ============================================================
class PSXFaceMeshBuilder:
    """Converte landmarks faciais em polígonos PSX"""

    def _v(self, lm: Dict[int, Tuple[int, int]], idx: int) -> PSXVertex:
        x, y = lm[idx]
        return PSXVertex(x, y)

    def _centroid(self, lm, indices) -> PSXVertex:
        """Centroide de um conjunto de landmarks"""
        xs = [lm[i][0] for i in indices]
        ys = [lm[i][1] for i in indices]
        return PSXVertex(sum(xs) // len(xs), sum(ys) // len(ys))

    def _fan_triangles(self, center: PSXVertex, ring_indices: List[int],
                       lm, color: int, tag: str) -> List[PSXPolygon]:
        """Cria triângulos em leque (fan) a partir de um centro e um anel"""
        polys = []
        n = len(ring_indices)
        for i in range(n):
            v1 = self._v(lm, ring_indices[i])
            v2 = self._v(lm, ring_indices[(i + 1) % n])
            # Ignora triângulos degenerados (área ~0)
            area = abs((v1.x - center.x) * (v2.y - center.y) -
                       (v2.x - center.x) * (v1.y - center.y))
            if area < 2:
                continue
            polys.append(PSXPolygon(
                command=0x20,
                color=color,
                vertices=[center, v1, v2],
                tag=f"{tag}[{i}]"
            ))
        return polys

    def build_face(self, lm: Dict[int, Tuple[int, int]]) -> List[PSXPolygon]:
        """Constrói malha completa do rosto"""
        polys = []

        # 1) ROSTO — triângulos em leque do centro (nariz) para o oval
        face_center = self._centroid(lm, [1, 4, 5, 6, 168, 197, 195])
        polys += self._fan_triangles(
            face_center, FaceLandmarkDetector.FACE_OVAL,
            lm, PSX_COLOR_SKIN, "face"
        )

        # 2) OLHOS — branco com pupila (2 triângulos por olho)
        for eye_idx, eye_name in [
            (FaceLandmarkDetector.LEFT_EYE, "eyeL"),
            (FaceLandmarkDetector.RIGHT_EYE, "eyeR"),
        ]:
            eye_center = self._centroid(lm, eye_idx)
            polys += self._fan_triangles(
                eye_center, eye_idx, lm, PSX_COLOR_WHITE, eye_name
            )

        # 3) SOBRANCELHAS — triângulos escuros
        for brow_idx, brow_name in [
            (FaceLandmarkDetector.LEFT_BROW, "browL"),
            (FaceLandmarkDetector.RIGHT_BROW, "browR"),
        ]:
            brow_center = self._centroid(lm, brow_idx)
            polys += self._fan_triangles(
                brow_center, brow_idx, lm, PSX_COLOR_BROWS, brow_name
            )

        # 4) NARIZ — triângulos em torno do centro
        nose_center = self._v(lm, 4)
        for i in range(len(FaceLandmarkDetector.NOSE) - 1):
            v1 = self._v(lm, FaceLandmarkDetector.NOSE[i])
            v2 = self._v(lm, FaceLandmarkDetector.NOSE[i + 1])
            polys.append(PSXPolygon(
                command=0x20,
                color=PSX_COLOR_SKIN_DARK,
                vertices=[nose_center, v1, v2],
                tag=f"nose[{i}]"
            ))

        # 5) BOCA — quadriláteros vermelhos entre landmarks dos lábios
        lips = FaceLandmarkDetector.LIPS_OUTER
        mouth_center = self._v(lm, 13)  # lábio superior centro
        for i in range(len(lips) - 1):
            v1 = self._v(lm, lips[i])
            v2 = self._v(lm, lips[i + 1])
            v3 = mouth_center
            # Triângulo em vez de quad (mais simples e robusto)
            polys.append(PSXPolygon(
                command=0x20,
                color=PSX_COLOR_RED,
                vertices=[v3, v1, v2],
                tag=f"mouth[{i}]"
            ))

        return polys


# ============================================================
# GERADOR DE ASM (foco: animação com frames)
# ============================================================
class PSXAsmGenerator:
    """
    Gera código ASM MIPS para PSX com suporte a animação por frames.

    Estratégia:
      1. Inicializa GPU (reset, display, drawing area)
      2. Loop principal: para cada frame, envia polígonos via FIFO GP0
      3. Delay entre frames (VBlank ou Timer)
    """

    def __init__(self, frames_per_vblank: int = 4):
        self.frames_per_vblank = frames_per_vblank
        self.lines: List[str] = []

    # -------- Utilitários de emissão --------
    def _e(self, s: str = ""):
        self.lines.append(s)

    def _e_comment(self, s: str):
        self._e(f"    ; {s}")

    def _e_section(self, title: str):
        self._e()
        self._e("; " + "=" * 58)
        self._e(f"; {title}")
        self._e("; " + "=" * 58)
        self._e()

    # -------- Blocos do ASM --------
    def _emit_header(self, exe_name: str = "FaceAnim.exe"):
        self._e("; " + "=" * 58)
        self._e("; PSX Face Animator - Gerado automaticamente por vc2asm.py")
        self._e("; Baseado nas especificacoes PSXSPX")
        self._e("; " + "=" * 58)
        self._e()
        self._e(".psx")
        self._e(f'.create "{exe_name}", 0x80010000-0x800')
        self._e()
        self._e(".org 0x80010000-0x800")
        self._e()
        self._e('    .db "PS-X EXE"')
        self._e("    .dw 0                       ; zero")
        self._e("    .dw 0                       ; zero")
        self._e("    .dw 0x80010000              ; initial PC")
        self._e("    .dw 0xFFFFFFFF              ; initial GP")
        self._e("    .dw 0x80010000              ; destination in RAM")
        self._e("    .dw ProgramEnd-ProgramStart ; filesize")
        self._e("    .dw 0                       ; memfill start")
        self._e("    .dw 0                       ; memfill size")
        self._e("    .dw 0                       ; SP base")
        self._e("    .dw 0                       ; SP offset")
        self._e("    .dw 0x801FFF00              ; initial SP")
        self._e("    .dw 0                       ; reserved")
        self._e()
        self._e(".org 0x80010000")
        self._e()
        self._e("ProgramStart:")

    def _emit_gpu_init(self):
        self._e_section("INICIALIZACAO DA GPU")
        self._e("    lui     t3, 0x1F80           ; t3 = 1F800000h (IO base)")
        self._e()
        self._e("    ; GP1(00h) - Reset GPU")
        self._e("    li      t0, 0x00000000")
        self._e("    sw      t0, 0x1814(t3)")
        self._e()
        self._e("    ; GP1(03h) - Display Enable (bit0=0 liga)")
        self._e("    li      t0, 0x03000000")
        self._e("    sw      t0, 0x1814(t3)")
        self._e()
        self._e("    ; GP1(08h) - Display Mode 320x240 NTSC 15bpp")
        self._e("    li      t0, 0x08000001")
        self._e("    sw      t0, 0x1814(t3)")
        self._e()
        self._e("    ; GP1(06h) - Horizontal Display Range")
        self._e("    li      t0, 0x06C60260")
        self._e("    sw      t0, 0x1814(t3)")
        self._e()
        self._e("    ; GP1(07h) - Vertical Display Range")
        self._e("    li      t0, 0x07042018")
        self._e("    sw      t0, 0x1814(t3)")
        self._e()
        self._e("    ; GP0(E3h) - Drawing Area Top-Left (0,0)")
        self._e("    li      t0, 0xE3000000")
        self._e("    sw      t0, 0x1810(t3)")
        self._e()
        self._e("    ; GP0(E4h) - Drawing Area Bottom-Right (319,239)")
        self._e("    li      t0, 0xE403BD3F")
        self._e("    sw      t0, 0x1810(t3)")
        self._e()
        self._e("    ; GP0(E5h) - Drawing Offset (0,0)")
        self._e("    li      t0, 0xE5000000")
        self._e("    sw      t0, 0x1810(t3)")
        self._e()
        self._e("    ; GP0(E1h) - Texture Page (nao usado, mas seguro)")
        self._e("    li      t0, 0xE1000000")
        self._e("    sw      t0, 0x1810(t3)")
        self._e()
        self._e("    ; Stack pointer")
        self._e("    li      sp, 0x801FFF00")

    def _emit_clear_screen_subroutine(self):
        """Sub-rotina: limpa a tela (fundo preto) via GP0(02h) Fill Rectangle"""
        self._e_section("SUB-ROTINA: Limpar tela (fundo preto)")
        self._e("ClearScreen:")
        self._e("    ; GP0(02h) - Fill Rectangle in VRAM")
        self._e("    li      t0, 0x02000000      ; comando fill (cor preta)")
        self._e("    sw      t0, 0x1810(t3)")
        self._e("    li      t0, 0x00000000      ; top-left (0,0)")
        self._e("    sw      t0, 0x1810(t3)")
        self._e("    li      t0, 0x00F00140      ; H=240, W=320")
        self._e("    sw      t0, 0x1810(t3)")
        self._e("    jr      ra")
        self._e("    nop")

    def _emit_wait_gpu_subroutine(self):
        """Sub-rotina: espera FIFO da GPU ficar pronta (GPUSTAT.26)"""
        self._e_section("SUB-ROTINA: Esperar GPU pronta")
        self._e("WaitGPU:")
        self._e("    ; Le GPUSTAT (1F801814h) ate bit26=1 (Ready to receive Cmd)")
        self._e("WaitGPU_Loop:")
        self._e("    lw      t0, 0x1814(t3)")
        self._e("    lui     t1, 0x0400          ; mascara bit26 (0x04000000)")
        self._e("    and     t0, t0, t1")
        self._e("    beqz    t0, WaitGPU_Loop")
        self._e("    nop")
        self._e("    jr      ra")
        self._e("    nop")

    def _emit_frame_data(self, frames: List[PSXFrame]):
        """Emite os dados dos frames na RAM (tabela de ponteiros + words)"""
        self._e_section("DADOS DOS FRAMES (na RAM, acima do codigo)")

        # Tabela de enderecos dos frames (uma word por frame)
        self._e("; Tabela de enderecos dos frames (usada pelo loop principal)")
        self._e("FrameTable:")
        for i, _ in enumerate(frames):
            self._e(f"    .dw Frame{i}_Data")
        self._e(f"    .dw 0                       ; terminador (NULL)")

        self._e("FrameTableEnd:")
        self._e()

        # Cada frame: sequence de words terminadas por 0xFFFFFFFF
        for i, frame in enumerate(frames):
            self._e(f"; --- Frame {i}: {frame.tag} ({len(frame.polygons)} poligonos) ---")
            self._e(f"Frame{i}_Data:")
            for poly in frame.polygons:
                self._e(f"    ; {poly.asm_comment()}")
                for w in poly.to_words():
                    self._e(f"    .dw 0x{w:08X}")
            self._e("    .dw 0xFFFFFFFF              ; FIM DO FRAME")
            self._e()

    def _emit_render_frame_subroutine(self):
        """
        Sub-rotina: renderiza um frame.
        Entrada: a0 = ponteiro para o bloco de words (terminado em 0xFFFFFFFF)
        """
        self._e_section("SUB-ROTINA: Renderizar um frame (a0 = ponteiro)")
        self._e("RenderFrame:")
        self._e("    ; Salva ra")
        self._e("    addiu   sp, sp, -8")
        self._e("    sw      ra, 0(sp)")
        self._e()
        self._e("    ; Limpa tela")
        self._e("    jal     ClearScreen")
        self._e("    nop")
        self._e()
        self._e("RenderFrame_Loop:")
        self._e("    lw      t0, 0(a0)           ; le word")
        self._e("    addiu   a0, a0, 4           ; avanca ponteiro")
        self._e("    li      t1, 0xFFFFFFFF")
        self._e("    beq     t0, t1, RenderFrame_Done")
        self._e("    nop")
        self._e()
        self._e("    ; Envia para GP0 (1F801810h)")
        self._e("    sw      t0, 0x1810(t3)")
        self._e("    j       RenderFrame_Loop")
        self._e("    nop")
        self._e()
        self._e("RenderFrame_Done:")
        self._e("    lw      ra, 0(sp)")
        self._e("    addiu   sp, sp, 8")
        self._e("    jr      ra")
        self._e("    nop")

    def _emit_delay_subroutine(self):
        """
        Sub-rotina: delay simples via contador de CPU.
        Entrada: a0 = numero de iteracoes (aprox. a0*4 ciclos)
        """
        self._e_section("SUB-ROTINA: Delay via contador (a0 = iteracoes)")
        self._e("Delay:")
        self._e("Delay_Loop:")
        self._e("    addiu   a0, a0, -1")
        self._e("    bgtz    a0, Delay_Loop")
        self._e("    nop")
        self._e("    jr      ra")
        self._e("    nop")

    def _emit_main_loop(self, num_frames: int):
        """Loop principal: alterna entre frames continuamente"""
        self._e_section("LOOP PRINCIPAL - Anima entre os frames")
        self._e("MainLoop:")
        self._e()
        self._e("    ; Reinicia indice do frame")
        self._e("    li      s0, 0               ; s0 = indice do frame atual")
        self._e()

        self._e("MainLoop_Frame:")
        self._e("    ; s1 = FrameTable[s0]")
        self._e("    la      t1, FrameTable")
        self._e("    sll     t2, s0, 2           ; t2 = s0 * 4")
        self._e("    addu    t1, t1, t2")
        self._e("    lw      s1, 0(t1)           ; s1 = ponteiro do frame")
        self._e("    beqz    s1, MainLoop_Restart")
        self._e("    nop")
        self._e()

        self._e("    ; Renderiza frame")
        self._e("    move    a0, s1")
        self._e("    jal     RenderFrame")
        self._e("    nop")
        self._e()

        self._e("    ; Delay entre frames (~30 vblanks)")
        self._e("    li      a0, 0x00080000")
        self._e("    jal     Delay")
        self._e("    nop")
        self._e()

        self._e("    ; Proximo frame")
        self._e("    addiu   s0, s0, 1")
        self._e("    j       MainLoop_Frame")
        self._e("    nop")
        self._e()

        self._e("MainLoop_Restart:")
        self._e("    j       MainLoop")
        self._e("    nop")
        self._e()

    # -------- Geração completa --------
    def generate(self, frames: List[PSXFrame], exe_name: str = "FaceAnim.exe") -> str:
        self.lines = []
        self._emit_header(exe_name)
        self._emit_gpu_init()
        self._emit_clear_screen_subroutine()
        self._emit_wait_gpu_subroutine()
        self._emit_render_frame_subroutine()
        self._emit_delay_subroutine()
        self._emit_main_loop(len(frames))
        self._emit_frame_data(frames)

        self._e()
        self._e("ProgramEnd:")
        self._e()
        return "\n".join(self.lines)


# ============================================================
# PIPELINE PRINCIPAL
# ============================================================
class PSXFacePipeline:
    """Captura -> processa -> gera ASM com animação"""

    def __init__(self):
        self.detector = FaceLandmarkDetector()
        self.builder = PSXFaceMeshBuilder()
        self.generator = PSXAsmGenerator()
        self.recorded_frames: List[PSXFrame] = []

    def capture_frame(self, bgr: np.ndarray) -> Optional[List[PSXPolygon]]:
        lm = self.detector.detect(bgr)
        if lm is None:
            return None
        return self.builder.build_face(lm)

    def add_recorded_frame(self, polys: List[PSXPolygon], tag: str = ""):
        self.recorded_frames.append(PSXFrame(polygons=polys, tag=tag or f"rec{len(self.recorded_frames)}"))

    def export_asm(self, filename: str = "face_anim.asm",
                   exe_name: str = "FaceAnim.exe"):
        if not self.recorded_frames:
            print("[AVISO] Nenhum frame gravado. Use 'S' durante a captura.")
            return

        # Corrige encoding (remove acentos problematicos no ASM)
        asm = self.generator.generate(self.recorded_frames, exe_name)
        asm = (asm.replace("ç", "c").replace("ă", "a")
                  .replace("ő", "o").replace("ę", "e")
                  .replace("Ç", "C").replace("Ă", "A"))

        with open(filename, "w", encoding="ascii", errors="replace") as f:
            f.write(asm)

        total_polys = sum(len(fr.polygons) for fr in self.recorded_frames)
        print(f"[OK] ASM exportado: {filename}")
        print(f"     Frames   : {len(self.recorded_frames)}")
        print(f"     Poligonos: {total_polys}")
        print(f"     Tamanho  : {len(asm)} bytes")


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
    print("  PSX Face Animator - Captura de Expressoes Faciais")
    print("=" * 60)
    print("  [S]  Grava o frame atual como um frame da animacao")
    print("  [A]  Alterna auto-gravacao (a cada ~200ms)")
    print("  [C]  Limpa todos os frames gravados")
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

        # Desenha landmarks (feedback visual)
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

        # HUD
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
                print(f"[REC] Frame {len(pipeline.recorded_frames)} "
                      f"({len(polys)} poligonos)")
            else:
                print("[REC] Nenhuma face detectada.")

        elif key == ord('a'):
            auto_record = not auto_record
            print(f"[AUTO] {'ON' if auto_record else 'OFF'}")

        elif key == ord('c'):
            pipeline.recorded_frames.clear()
            print("[CLR] Todos os frames foram apagados.")

        elif key == ord('e'):
            pipeline.export_asm("face_anim.asm", "FaceAnim.exe")

        # Auto-gravacao a cada 200ms
        if auto_record and landmarks:
            now = time.time()
            if now - last_record_time >= 0.2:
                polys = pipeline.builder.build_face(landmarks)
                pipeline.add_recorded_frame(polys, tag=f"auto{len(pipeline.recorded_frames)}")
                last_record_time = now
                print(f"[AUTO] Frame {len(pipeline.recorded_frames)} gravado.")

    cap.release()
    cv2.destroyAllWindows()


if __name__ == "__main__":
    main()