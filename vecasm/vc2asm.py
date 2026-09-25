"""
vc2asm.py - PSX Face Animation Generator
Captura expressoes faciais e gera ASM com animacao por frames.

Correcoes aplicadas:
- Load delay (nop apos lw antes de usar o registrador)
- .close no final do ASM (armips)
- Criacao automatica da pasta \\RelPSX
- Indentacao do metodo export_asm
- Encoding ASCII no ASM (sem acentos)
- BUGFIX CRITICO: RenderFrame nao destroi mais s0 (usa t9)
- BUGFIX CRITICO: base IO em s7 (callee-saved) em vez de t3
- BUGFIX: boca/nariz fecham o fan (ultimo -> primeiro)
- BUGFIX: capture_frame reusa landmarks ja detectados
- Winding consistente nos fans (ordenacao por angulo)
- Removido codigo morto

Baseado em PSXSPX Specifications:
- GPU Render Polygon Commands (p.5)
- GPU Memory Transfer Commands (p.8)
- GPU I/O Ports (p.3-4)
- DMA Channels (p.38)
"""

import os
import sys
import time
import math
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
PSX_COLOR_WHITE      = 0x00FFFFFF   # Branco (olhos)
PSX_COLOR_RED        = 0x000000FF   # Vermelho (boca)
PSX_COLOR_BROWS      = 0x00403020   # Sobrancelhas

# Caminho do EXE de saida (relativo a raiz do drive atual)
PSX_EXE_PATH = "\\RelPSX\\FaceAnim.exe"


# ============================================================
# ESTRUTURAS DE DADOS
# ============================================================
@dataclass
class PSXVertex:
    """Vertice PSX (11 bits signed X, 11 bits signed Y)"""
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
    """Poligono PSX: comando + cor + vertices"""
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
    """Um frame da animacao (conjunto de poligonos)"""
    polygons: List[PSXPolygon]
    duration: int = 4
    tag: str = "frame"

    def total_words(self) -> int:
        return sum(len(p.to_words()) for p in self.polygons)


# ============================================================
# DETECTOR DE LANDMARKS (MediaPipe FaceMesh)
# ============================================================
class FaceLandmarkDetector:
    """Wrapper do MediaPipe FaceMesh"""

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
        """Retorna dicionario {idx: (x_psx, y_psx)} ou None"""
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
# CONSTRUTOR DE MALHA FACIAL (landmarks -> poligonos)
# ============================================================
class PSXFaceMeshBuilder:
    """Converte landmarks faciais em poligonos PSX"""

    def _v(self, lm: Dict[int, Tuple[int, int]], idx: int) -> PSXVertex:
        x, y = lm[idx]
        return PSXVertex(x, y)

    def _centroid(self, lm, indices) -> PSXVertex:
        xs = [lm[i][0] for i in indices]
        ys = [lm[i][1] for i in indices]
        return PSXVertex(sum(xs) // len(xs), sum(ys) // len(ys))

    def _sort_ring_ccw(self, center: PSXVertex,
                        ring_indices: List[int],
                        lm) -> List[int]:
        """Ordena os indices do anel por angulo em torno do centro (CCW)."""
        def angle(idx):
            x, y = lm[idx]
            return math.atan2(y - center.y, x - center.x)
        return sorted(ring_indices, key=angle)

    def _fan_triangles(self, center: PSXVertex, ring_indices: List[int],
                       lm, color: int, tag: str,
                       close_ring: bool = True) -> List[PSXPolygon]:
        """
        Gera triangulos em leque do centro para o anel.
        Se close_ring=True, conecta o ultimo vertice ao primeiro (fan fechado).
        Winding consistente (CCW) por ordenacao angular.
        """
        polys = []
        ring = self._sort_ring_ccw(center, ring_indices, lm)
        n = len(ring)
        if n < 2:
            return polys

        pairs = [(i, i + 1) for i in range(n - 1)]
        if close_ring:
            pairs.append((n - 1, 0))

        for i, (ia, ib) in enumerate(pairs):
            v1 = self._v(lm, ring[ia])
            v2 = self._v(lm, ring[ib])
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

    def _strip_triangles(self, chain_indices: List[int], pivot_idx: int,
                         lm, color: int, tag: str) -> List[PSXPolygon]:
        """
        Gera triangulos em leque a partir de um pivot unico sobre uma cadeia
        aberta (usado para nariz). Nao fecha o anel (cadeia aberta).
        """
        polys = []
        pivot = self._v(lm, pivot_idx)
        n = len(chain_indices)
        for i in range(n - 1):
            v1 = self._v(lm, chain_indices[i])
            v2 = self._v(lm, chain_indices[i + 1])
            area = abs((v1.x - pivot.x) * (v2.y - pivot.y) -
                       (v2.x - pivot.x) * (v1.y - pivot.y))
            if area < 2:
                continue
            polys.append(PSXPolygon(
                command=0x20,
                color=color,
                vertices=[pivot, v1, v2],
                tag=f"{tag}[{i}]"
            ))
        return polys

    def build_face(self, lm: Dict[int, Tuple[int, int]]) -> List[PSXPolygon]:
        polys = []

        # 1) Rosto (fan fechado do oval)
        face_center = self._centroid(lm, [1, 4, 5, 6, 168, 197, 195])
        polys += self._fan_triangles(
            face_center, FaceLandmarkDetector.FACE_OVAL,
            lm, PSX_COLOR_SKIN, "face", close_ring=True
        )

        # 2) Olhos (fan fechado)
        for eye_idx, eye_name in [
            (FaceLandmarkDetector.LEFT_EYE, "eyeL"),
            (FaceLandmarkDetector.RIGHT_EYE, "eyeR"),
        ]:
            eye_center = self._centroid(lm, eye_idx)
            polys += self._fan_triangles(
                eye_center, eye_idx, lm, PSX_COLOR_WHITE,
                eye_name, close_ring=True
            )

        # 3) Sobrancelhas (fan fechado)
        for brow_idx, brow_name in [
            (FaceLandmarkDetector.LEFT_BROW, "browL"),
            (FaceLandmarkDetector.RIGHT_BROW, "browR"),
        ]:
            brow_center = self._centroid(lm, brow_idx)
            polys += self._fan_triangles(
                brow_center, brow_idx, lm, PSX_COLOR_BROWS,
                brow_name, close_ring=True
            )

        # 4) Nariz (leque a partir da ponta, sobre cadeia aberta)
        polys += self._strip_triangles(
            FaceLandmarkDetector.NOSE, 4, lm, PSX_COLOR_SKIN_DARK, "nose"
        )

        # 5) Boca (fan fechado em torno do centro dos labios)
        lips = FaceLandmarkDetector.LIPS_OUTER
        mouth_center = self._v(lm, 13)
        polys += self._fan_triangles(
            mouth_center, lips, lm, PSX_COLOR_RED,
            "mouth", close_ring=True
        )

        return polys


# ============================================================
# GERADOR DE ASM (com load-delay corrigido + .close)
# ============================================================
class PSXAsmGenerator:
    """
    Gera codigo ASM MIPS para PSX com animacao por frames.

    Registradores de convencao usados:
      s7  = base dos I/O ports (0x1F800000)  -- callee-saved
      s0  = indice do frame atual            -- callee-saved
      s1  = ponteiro do frame atual          -- callee-saved
      t9  = ponteiro de varredura do frame   -- temp, salvo no RenderFrame
    """

    def __init__(self):
        self.lines: List[str] = []

    def _e(self, s: str = ""):
        self.lines.append(s)

    def _e_section(self, title: str):
        self._e()
        self._e("; " + "=" * 58)
        self._e(f"; {title}")
        self._e("; " + "=" * 58)
        self._e()

    # ---------------- HEADER ----------------
    def _emit_header(self, exe_path: str = PSX_EXE_PATH):
        self._e("; " + "=" * 58)
        self._e("; PSX Face Animator - Gerado por vc2asm.py")
        self._e("; Baseado nas especificacoes PSXSPX")
        self._e("; " + "=" * 58)
        self._e()
        self._e(".psx")
        self._e(f'.create "{exe_path}", 0x80010000-0x800')
        self._e()
        self._e(".org 0x80010000-0x800")
        self._e()
        self._e('    .db "PS-X EXE"')
        self._e("    .dw 0                       ; zero")
        self._e("    .dw 0                       ; zero")
        self._e("    .dw 0x80010000              ; initial PC")
        self._e("    .dw 0                       ; initial GP (R28)")
        self._e("    .dw 0x80010000              ; destination in RAM")
        self._e("    .dw ProgramEnd-ProgramStart ; filesize")
        self._e("    .dw 0                       ; memfill start")
        self._e("    .dw 0                       ; memfill size")
        self._e("    .dw 0x801FFF00              ; initial SP base")
        self._e("    .dw 0                       ; initial SP offset")
        self._e("    .dw 0                       ; reserved")
        self._e("    .dw 0                       ; reserved")
        self._e()
        self._e(".org 0x80010000")
        self._e()
        self._e("ProgramStart:")

    # ---------------- INIT GPU ----------------
    def _emit_gpu_init(self):
        self._e_section("INICIALIZACAO DA GPU")
        self._e("    ; s7 = base dos I/O ports (callee-saved, sobrevive a tudo)")
        self._e("    lui     s7, 0x1F80           ; s7 = 0x1F800000")
        self._e("    li      sp, 0x801FFF00       ; stack pointer")
        self._e()
        self._e("    ; GP1(00h) - Reset GPU")
        self._e("    li      t0, 0x00000000")
        self._e("    sw      t0, 0x1814(s7)")
        self._e()
        self._e("    ; GP1(03h) - Display Enable (bit0=0 = ON)")
        self._e("    li      t0, 0x03000000")
        self._e("    sw      t0, 0x1814(s7)")
        self._e()
        self._e("    ; GP1(08h) - Display Mode 320x240 NTSC 15bpp")
        self._e("    li      t0, 0x08000001")
        self._e("    sw      t0, 0x1814(s7)")
        self._e()
        self._e("    ; GP1(06h) - Horizontal Display Range")
        self._e("    li      t0, 0x06C60260")
        self._e("    sw      t0, 0x1814(s7)")
        self._e()
        self._e("    ; GP1(07h) - Vertical Display Range")
        self._e("    li      t0, 0x07042018")
        self._e("    sw      t0, 0x1814(s7)")
        self._e()
        self._e("    ; GP0(E3h) - Drawing Area Top-Left (0,0)")
        self._e("    li      t0, 0xE3000000")
        self._e("    sw      t0, 0x1810(s7)")
        self._e()
        self._e("    ; GP0(E4h) - Drawing Area Bottom-Right (319,239)")
        self._e("    li      t0, 0xE403BD3F")
        self._e("    sw      t0, 0x1810(s7)")
        self._e()
        self._e("    ; GP0(E5h) - Drawing Offset (0,0)")
        self._e("    li      t0, 0xE5000000")
        self._e("    sw      t0, 0x1810(s7)")
        self._e()
        self._e("    ; GP0(E6h) - Mask Bit Setting (off)")
        self._e("    li      t0, 0xE6000000")
        self._e("    sw      t0, 0x1810(s7)")
        self._e()

    # ---------------- SUB: ClearScreen ----------------
    def _emit_clear_screen(self):
        self._e_section("SUB: ClearScreen - fill VRAM com preto")
        self._e("ClearScreen:")
        self._e("    li      t0, 0x02000000       ; GP0(02h) Fill Rectangle")
        self._e("    sw      t0, 0x1810(s7)")
        self._e("    li      t0, 0x00000000       ; XY = (0,0)")
        self._e("    sw      t0, 0x1810(s7)")
        self._e("    li      t0, 0x00F00140       ; H=240, W=320")
        self._e("    sw      t0, 0x1810(s7)")
        self._e("    jr      ra")
        self._e("    nop")

    # ---------------- SUB: WaitGPU (LOAD DELAY CORRIGIDO) ----------------
    def _emit_wait_gpu(self):
        self._e_section("SUB: WaitGPU - espera FIFO GP0 ficar pronto")
        self._e("; Le GPUSTAT (1F801814h) ate bit26=1 (Ready to receive Cmd)")
        self._e("WaitGPU:")
        self._e("    lui     t1, 0x0400           ; t1 = mascara bit26")
        self._e("WaitGPU_Lop:")
        self._e("    lw      t2, 0x1814(s7)       ; le GPUSTAT em t2")
        self._e("    nop                          ; <-- load delay: espera")
        self._e("    and     t2, t2, t1           ; t2 = GPUSTAT & bit26")
        self._e("    beqz    t2, WaitGPU_Lop")
        self._e("    nop                          ; <-- branch delay slot")
        self._e("    jr      ra")
        self._e("    nop                          ; <-- branch delay slot")

    # ---------------- SUB: RenderFrame (LOAD DELAY CORRIGIDO) ----------------
    def _emit_render_frame(self):
        self._e_section("SUB: RenderFrame - a0 = ptr para lista de words")
        self._e("; USA t9 (nao s0!) para nao destruir o indice do MainFrame.")
        self._e("; Salva/restaura ra e t9. s7/s0/s1 sao preservados.")
        self._e("RenderFrame:")
        self._e("    addiu   sp, sp, -8")
        self._e("    sw      ra, 0(sp)")
        self._e("    sw      t9, 4(sp)")
        self._e("    move    t9, a0               ; t9 = ptr atual")
        self._e()
        self._e("    ; Limpa tela antes de desenhar")
        self._e("    jal     ClearScreen")
        self._e("    nop")
        self._e()
        self._e("RenderLoop:")
        self._e("    lw      t0, 0(t9)            ; le word do frame")
        self._e("    nop                          ; <-- load delay")
        self._e("    addiu   t9, t9, 4            ; avanca ponteiro")
        self._e("    li      t1, 0xFFFFFFFF")
        self._e("    beq     t0, t1, RenderDone   ; fim do frame?")
        self._e("    nop                          ; <-- branch delay slot")
        self._e()
        self._e("    ; Espera FIFO da GPU ter espaco")
        self._e("    jal     WaitGPU")
        self._e("    nop")
        self._e()
        self._e("    ; Envia word para GP0")
        self._e("    sw      t0, 0x1810(s7)")
        self._e("    j       RenderLoop")
        self._e("    nop                          ; <-- branch delay slot")
        self._e()
        self._e("RenderDone:")
        self._e("    lw      ra, 0(sp)")
        self._e("    lw      t9, 4(sp)")
        self._e("    addiu   sp, sp, 8")
        self._e("    jr      ra")
        self._e("    nop                          ; <-- branch delay slot")

    # ---------------- SUB: Delay ----------------
    def _emit_delay(self):
        self._e_section("SUB: Delay - a0 = numero de iteracoes")
        self._e("Delay:")
        self._e("DelayLoop:")
        self._e("    addiu   a0, a0, -1")
        self._e("    bgtz    a0, DelayLoop")
        self._e("    nop                          ; <-- branch delay slot")
        self._e("    jr      ra")
        self._e("    nop                          ; <-- branch delay slot")

    # ---------------- MAIN LOOP (LOAD DELAY CORRIGIDO) ----------------
    def _emit_main_loop(self, num_frames: int):
        self._e_section("LOOP PRINCIPAL - anima entre os frames")
        self._e("; s0 = indice do frame (preservado entre chamadas)")
        self._e("; s1 = ponteiro do frame atual (preservado)")
        self._e("MainLoop:")
        self._e("    li      s0, 0                ; s0 = indice do frame")
        self._e()
        self._e("MainFrame:")
        self._e("    la      t1, FrameTable")
        self._e("    sll     t2, s0, 2            ; t2 = s0 * 4")
        self._e("    addu    t1, t1, t2")
        self._e("    lw      s1, 0(t1)            ; s1 = ptr do frame")
        self._e("    nop                          ; <-- load delay")
        self._e("    beqz    s1, MainRestart      ; fim da tabela?")
        self._e("    nop                          ; <-- branch delay slot")
        self._e()
        self._e("    ; Renderiza frame atual")
        self._e("    move    a0, s1")
        self._e("    jal     RenderFrame")
        self._e("    nop")
        self._e()
        self._e("    ; Delay entre frames (~0.05s a 33MHz)")
        self._e("    li      a0, 0x00080000")
        self._e("    jal     Delay")
        self._e("    nop")
        self._e()
        self._e("    ; Proximo frame")
        self._e("    addiu   s0, s0, 1")
        self._e("    j       MainFrame")
        self._e("    nop                          ; <-- branch delay slot")
        self._e()
        self._e("MainRestart:")
        self._e("    j       MainLoop")
        self._e("    nop                          ; <-- branch delay slot")

    # ---------------- DADOS DOS FRAMES ----------------
    def _emit_frame_data(self, frames: List[PSXFrame]):
        self._e_section("DADOS DOS FRAMES (dentro do range do EXE)")
        self._e("    .align 4                     ; alinhamento p/ lw")
        self._e()
        self._e("; Tabela de ponteiros para cada frame")
        self._e("FrameTable:")
        for i, _ in enumerate(frames):
            self._e(f"    .dw Frame{i}_Data")
        self._e("    .dw 0                       ; terminador NULL")
        self._e()

        for i, frame in enumerate(frames):
            self._e(f"; ---- Frame {i} ({frame.tag}, {len(frame.polygons)} polys) ----")
            self._e(f"Frame{i}_Data:")
            for poly in frame.polygons:
                self._e(f"    ; {poly.asm_comment()}")
                for w in poly.to_words():
                    self._e(f"    .dw 0x{w:08X}")
            self._e("    .dw 0xFFFFFFFF              ; FIM DO FRAME")
            self._e()

    # ---------------- GENERATE ----------------
    def generate(self, frames: List[PSXFrame],
                 exe_path: str = PSX_EXE_PATH) -> str:
        self.lines = []
        self._emit_header(exe_path)
        self._emit_gpu_init()
        self._emit_clear_screen()
        self._emit_wait_gpu()
        self._emit_render_frame()
        self._emit_delay()
        self._emit_main_loop(len(frames))
        self._emit_frame_data(frames)

        # ProgramEnd + .close (armips exige .close para fechar o .create)
        self._e()
        self._e("ProgramEnd:")
        self._e(".close")
        return "\n".join(self.lines)


# ============================================================
# PIPELINE PRINCIPAL
# ============================================================
class PSXFacePipeline:
    """Captura -> processa -> gera ASM com animacao"""

    def __init__(self):
        self.detector = FaceLandmarkDetector()
        self.builder = PSXFaceMeshBuilder()
        self.generator = PSXAsmGenerator()
        self.recorded_frames: List[PSXFrame] = []

    def capture_frame(self, landmarks: Dict[int, Tuple[int, int]]
                      ) -> Optional[List[PSXPolygon]]:
        """
        Constroi poligonos a partir de landmarks JA DETECTADOS.
        (Evita rodar o MediaPipe duas vezes por frame.)
        """
        if landmarks is None:
            return None
        return self.builder.build_face(landmarks)

    def add_recorded_frame(self, polys: List[PSXPolygon], tag: str = ""):
        self.recorded_frames.append(PSXFrame(
            polygons=polys,
            tag=tag or f"rec{len(self.recorded_frames)}"
        ))

    def export_asm(self, filename: str = "face_anim.asm",
                   exe_path: str = PSX_EXE_PATH):
        """
        Gera o ASM e garante a pasta \\RelPSX na raiz do drive atual.
        (O caminho do ASM em si NAO foi alterado, conforme pedido.)
        """
        if not self.recorded_frames:
            print("[AVISO] Nenhum frame gravado. Use 'S' durante a captura.")
            return

        # 1) Gera o conteudo ASM
        asm = self.generator.generate(self.recorded_frames, exe_path)

        # 2) Rede de seguranca: remove acentos caso algum escape
        asm = (asm.replace("ç", "c").replace("ă", "a")
                  .replace("ő", "o").replace("ę", "e")
                  .replace("Ç", "C").replace("Ă", "A")
                  .replace("é", "e").replace("á", "a")
                  .replace("í", "i").replace("ó", "o")
                  .replace("ú", "u").replace("ã", "a")
                  .replace("õ", "o").replace("â", "a")
                  .replace("ê", "e").replace("ô", "o"))

        # 3) Escreve o .asm na pasta atual
        with open(filename, "w", encoding="ascii", errors="replace") as f:
            f.write(asm)

        # 4) Cria a pasta de destino do EXE (\\RelPSX na raiz do drive)
        drive = os.path.splitdrive(os.getcwd())[0]  # ex: "D:"
        if not drive:
            drive = "C:"
        exe_dir_rel = os.path.dirname(exe_path)      # "\\RelPSX"
        exe_dir_abs = drive + exe_dir_rel            # "D:\\RelPSX"

        if not os.path.isdir(exe_dir_abs):
            try:
                os.makedirs(exe_dir_abs, exist_ok=True)
                print(f"[OK] Pasta criada: {exe_dir_abs}")
            except Exception as e:
                print(f"[AVISO] Nao foi possivel criar {exe_dir_abs}: {e}")

        # 5) Relatorio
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
            # Reusa os landmarks ja detectados neste frame
            polys = pipeline.capture_frame(landmarks)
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
            pipeline.export_asm("face_anim.asm", PSX_EXE_PATH)

        # Auto-gravacao a cada 200ms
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