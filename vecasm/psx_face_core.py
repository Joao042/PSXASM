# -*- coding: utf-8 -*-
"""
psx_face_core.py
-----------------
Núcleo de conversão: landmarks faciais (2D) -> malha de polígonos (Delaunay)
-> comandos de GPU do PlayStation 1 -> texto assembly (sintaxe armips,
compatível com o testeLinhas.asm fornecido: .psx / .create / .org / .db / .dw).

Este módulo NÃO depende de OpenCV nem de MediaPipe: recebe apenas listas de
pontos (x, y) em pixels. Isso permite testá-lo isoladamente (veja selftest.py)
e reaproveitá-lo tanto para captura ao vivo (webcam) quanto para imagens
estáticas já salvas em disco.
"""

from __future__ import annotations
from dataclasses import dataclass, field
from typing import List, Tuple, Sequence, Optional
import numpy as np

try:
    from scipy.spatial import Delaunay
except ImportError as e:  # pragma: no cover
    raise ImportError(
        "Este script precisa do pacote 'scipy' (pip install scipy --break-system-packages)"
    ) from e


# ---------------------------------------------------------------------------
# Constantes de hardware (conferidas em PSXSPX_Specifications.pdf)
# ---------------------------------------------------------------------------
IO_BASE_HI = 0x1F80          # lui t3, 0x1F80  ->  t3 = 0x1F800000
GP0_GP1_OFFSET = 0x1810      # GPU (GP0 escrita de comandos / GP1 controle)
GPUSTAT_OFFSET = 0x1814      # GPUSTAT / GP1
ISTAT_OFFSET = 0x1070        # 1F801070h I_STAT - bit0 = IRQ0 VBLANK

CMD_FLAT_TRI_OPAQUE = 0x20   # GP0(20h) Monochrome three-point polygon, opaque
CMD_LINE_OPAQUE = 0x40       # GP0(40h) Monochrome line, opaque
CMD_POLYLINE_OPAQUE = 0x48   # GP0(48h) Monochrome poly-line, opaque
POLYLINE_TERMINATOR = 0x55555555

SCREEN_W = 320
SCREEN_H = 240


# ---------------------------------------------------------------------------
# Estruturas de dados
# ---------------------------------------------------------------------------
@dataclass
class CapturedFrame:
    """Um frame capturado: pixels originais (BGR, opcional) + landmarks (x,y) em pixels da imagem original."""
    landmarks_px: List[Tuple[float, float]]
    image_bgr: Optional[np.ndarray] = None          # usado para amostrar cor real da pele
    label: str = ""                                   # rótulo opcional (ex.: "neutro", "sorriso")


@dataclass
class FaceTopology:
    """Topologia fixa (índices de landmarks + triângulos) reaproveitada em todos os frames
    para evitar 'flicker' de retriangulação entre frames de uma mesma animação."""
    landmark_indices: List[int]                       # índice do landmark (0..467) por posição
    triangles: np.ndarray                              # (T,3) índices *posicionais* dentro de landmark_indices


# ---------------------------------------------------------------------------
# 1) Seleção de pontos (densidade da malha)
# ---------------------------------------------------------------------------
def contour_indices_from_mediapipe() -> List[int]:
    """Retorna os índices únicos de landmarks usados pelo contorno padrão do
    MediaPipe Face Mesh (rosto, sobrancelhas, olhos, lábios) — cerca de 130 pontos."""
    import mediapipe as mp
    conn = mp.solutions.face_mesh.FACEMESH_CONTOURS
    idx = set()
    for a, b in conn:
        idx.add(a)
        idx.add(b)
    return sorted(idx)


def select_landmark_indices(density: str, max_points: Optional[int] = None) -> List[int]:
    """density: 'minimal' (~35 pts), 'low' (só contornos, ~130 pts), 'medium' (~230 pts),
    'high' (468 pts, malha completa). max_points: se informado, faz uma amostragem
    uniforme para nunca ultrapassar esse total de pontos (reduz diretamente o
    numero de triangulos/poligonos gerados, ja que triangulos ~= 2*pontos)."""
    base = contour_indices_from_mediapipe()
    if density == "minimal":
        idx = base[::4]  # ~1 a cada 4 pontos do contorno -> malha bem mais leve
    elif density == "low":
        idx = base[::2]  # ~1 a cada 2 pontos do contorno -> reduz pela metade
    else:
        total = 468
        if density == "medium":
            step = 3
        elif density == "high":
            step = 1
        else:
            raise ValueError(f"density invalida: {density!r} (use minimal/low/medium/high)")
        extra = set(range(0, total, step))
        idx = sorted(set(base) | extra)

    idx = sorted(set(idx))
    if max_points is not None and len(idx) > max_points:
        # amostragem uniforme (mantem a distribuicao espacial ao inves de so cortar o final)
        positions = np.linspace(0, len(idx) - 1, num=max_points)
        idx = sorted({idx[int(round(p))] for p in positions})
    return idx


# ---------------------------------------------------------------------------
# 2) Topologia (triangulação de Delaunay) — calculada 1x e reaproveitada
# ---------------------------------------------------------------------------
def build_topology(first_frame_landmarks: Sequence[Tuple[float, float]], indices: Sequence[int]) -> FaceTopology:
    pts = np.array([first_frame_landmarks[i] for i in indices], dtype=np.float64)
    tri = Delaunay(pts)
    return FaceTopology(landmark_indices=list(indices), triangles=tri.simplices.copy())


# ---------------------------------------------------------------------------
# 3) Mapeamento de coordenadas: pixels da câmera -> canvas 320x240 do PS1
# ---------------------------------------------------------------------------
@dataclass
class CanvasMapper:
    scale: float
    offx: float
    offy: float
    target_w: int = SCREEN_W
    target_h: int = SCREEN_H

    def map(self, p: Tuple[float, float]) -> Tuple[int, int]:
        x = int(round((p[0]) * self.scale + self.offx))
        y = int(round((p[1]) * self.scale + self.offy))
        x = max(0, min(self.target_w - 1, x))
        y = max(0, min(self.target_h - 1, y))
        return x, y


def calibrate_mapper(reference_points: Sequence[Tuple[float, float]],
                      target=(SCREEN_W, SCREEN_H), margin: int = 24,
                      padding_pct: float = 0.15) -> CanvasMapper:
    """Calibra UMA vez (normalmente a partir do primeiro frame, ex.: expressão neutra)
    e reaproveita a mesma escala/offset em todos os frames da animação, para que
    o movimento real das expressões apareça (em vez de ser 'escondido' por um
    reenquadramento automático a cada frame)."""
    xs = [p[0] for p in reference_points]
    ys = [p[1] for p in reference_points]
    minx, maxx = min(xs), max(xs)
    miny, maxy = min(ys), max(ys)
    w = (maxx - minx) or 1.0
    h = (maxy - miny) or 1.0
    pad_x = w * padding_pct
    pad_y = h * padding_pct
    minx -= pad_x
    maxx += pad_x
    miny -= pad_y
    maxy += pad_y
    w = maxx - minx
    h = maxy - miny

    avail_w = target[0] - 2 * margin
    avail_h = target[1] - 2 * margin
    scale = min(avail_w / w, avail_h / h)
    offx = margin + (avail_w - w * scale) / 2 - minx * scale
    offy = margin + (avail_h - h * scale) / 2 - miny * scale
    return CanvasMapper(scale=scale, offx=offx, offy=offy, target_w=target[0], target_h=target[1])


# ---------------------------------------------------------------------------
# 4) Amostragem de cor (deixa o polígono com a cor real da pele/feição)
# ---------------------------------------------------------------------------
def sample_color_rgb(image_bgr: Optional[np.ndarray], px: Tuple[float, float],
                      fallback=(224, 172, 132)) -> Tuple[int, int, int]:
    if image_bgr is None:
        return fallback
    h, w = image_bgr.shape[:2]
    x = int(max(0, min(w - 1, round(px[0]))))
    y = int(max(0, min(h - 1, round(px[1]))))
    b, g, r = image_bgr[y, x][:3]
    return int(r), int(g), int(b)


# ---------------------------------------------------------------------------
# 4b) Grade de referência (desenhada na propria tela do PS1, via GPU)
# ---------------------------------------------------------------------------
def emit_grid_subroutine(step: int = 40, color: Tuple[int, int, int] = (60, 60, 60),
                          target=(SCREEN_W, SCREEN_H)) -> Tuple[str, int]:
    """Gera a sub-rotina DrawGrid: desenha linhas verticais/horizontais a cada
    `step` pixels, mais a borda da tela, usando GP0(40h) (linha monocromatica).
    Serve pra visualizar rapidamente em que regiao da tela 320x240 os poligonos
    do rosto estao caindo. E chamada 1x por VBlank, antes de desenhar o rosto,
    entao o rosto (opaco) fica por cima da grade onde se sobrepoe."""
    w, h = target
    r, g, b = color
    cmd = (CMD_LINE_OPAQUE << 24) | (b << 16) | (g << 8) | r

    lines = ["DrawGrid:\n"]
    count = 0

    x = step
    while x < w:
        lines.append(f"    ; grade vertical x={x}\n")
        lines.append(_li_sw(cmd))
        lines.append(_li_sw(_vertex_word(x, 0)))
        lines.append(_li_sw(_vertex_word(x, h - 1)))
        x += step
        count += 1

    y = step
    while y < h:
        lines.append(f"    ; grade horizontal y={y}\n")
        lines.append(_li_sw(cmd))
        lines.append(_li_sw(_vertex_word(0, y)))
        lines.append(_li_sw(_vertex_word(w - 1, y)))
        y += step
        count += 1

    corners = [(0, 0), (w - 1, 0), (w - 1, h - 1), (0, h - 1), (0, 0)]
    lines.append("    ; borda da tela\n")
    for (x0, y0), (x1, y1) in zip(corners, corners[1:]):
        lines.append(_li_sw(cmd))
        lines.append(_li_sw(_vertex_word(x0, y0)))
        lines.append(_li_sw(_vertex_word(x1, y1)))
        count += 1

    lines.append("    jr      ra\n    nop\n\n")
    return "".join(lines), count


# ---------------------------------------------------------------------------
# 5) Geração de ASM
# ---------------------------------------------------------------------------
def _li_sw(val: int, indent: str = "    ") -> str:
    return f"{indent}li      t0, 0x{val & 0xFFFFFFFF:08X}\n{indent}sw      t0, 0x{GP0_GP1_OFFSET:04X}(t3)\n"


def _vertex_word(x: int, y: int) -> int:
    return ((y & 0xFFFF) << 16) | (x & 0xFFFF)


def emit_polygon_frame(frame_index: int, topology: FaceTopology, frame: CapturedFrame,
                        mapper: CanvasMapper) -> Tuple[str, int]:
    """Gera a sub-rotina FrameNNNN: desenhando um triângulo (polígono) GPU por
    face da triangulação. Retorna (texto_asm, numero_de_triangulos)."""
    idx = topology.landmark_indices
    canvas_pts = [mapper.map(frame.landmarks_px[i]) for i in idx]

    lines = [f"Frame{frame_index:04d}:{'  ; ' + frame.label if frame.label else ''}\n"]
    for n, (a, b, c) in enumerate(topology.triangles):
        (x0, y0), (x1, y1), (x2, y2) = canvas_pts[a], canvas_pts[b], canvas_pts[c]
        centroid_px = (
            (frame.landmarks_px[idx[a]][0] + frame.landmarks_px[idx[b]][0] + frame.landmarks_px[idx[c]][0]) / 3.0,
            (frame.landmarks_px[idx[a]][1] + frame.landmarks_px[idx[b]][1] + frame.landmarks_px[idx[c]][1]) / 3.0,
        )
        r, g, bl = sample_color_rgb(frame.image_bgr, centroid_px)
        cmd = (CMD_FLAT_TRI_OPAQUE << 24) | (bl << 16) | (g << 8) | r
        lines.append(f"    ; poligono {n}: ({x0},{y0}) ({x1},{y1}) ({x2},{y2}) cor=({r},{g},{bl})\n")
        lines.append(_li_sw(cmd))
        lines.append(_li_sw(_vertex_word(x0, y0)))
        lines.append(_li_sw(_vertex_word(x1, y1)))
        lines.append(_li_sw(_vertex_word(x2, y2)))
    lines.append("    jr      ra\n    nop\n\n")
    return "".join(lines), len(topology.triangles)


def emit_wireframe_frame(frame_index: int, topology: FaceTopology, frame: CapturedFrame,
                          mapper: CanvasMapper) -> Tuple[str, int]:
    """Modo alternativo (mais leve): desenha só as arestas da malha como linhas,
    no mesmo estilo do testeLinhas.asm original (opcode 0x40), 1 linha por aresta."""
    idx = topology.landmark_indices
    canvas_pts = [mapper.map(frame.landmarks_px[i]) for i in idx]
    edges = set()
    for a, b, c in topology.triangles:
        for u, v in ((a, b), (b, c), (c, a)):
            edges.add((min(u, v), max(u, v)))

    lines = [f"Frame{frame_index:04d}:{'  ; ' + frame.label if frame.label else ''}\n"]
    for n, (a, b) in enumerate(sorted(edges)):
        (x0, y0), (x1, y1) = canvas_pts[a], canvas_pts[b]
        lines.append(f"    ; linha {n}: ({x0},{y0}) -> ({x1},{y1})\n")
        lines.append(_li_sw(0x40FFFFFF))
        lines.append(_li_sw(_vertex_word(x0, y0)))
        lines.append(_li_sw(_vertex_word(x1, y1)))
    lines.append("    jr      ra\n    nop\n\n")
    return "".join(lines), len(edges)


# ---------------------------------------------------------------------------
# 6) Programa completo (cabeçalho PS-EXE + init GPU + loop de animação + frames)
# ---------------------------------------------------------------------------
HEADER_TEMPLATE = """.psx
.create "{exe_path}", 0x80010000-0x800

    .org 0x80010000-0x800

    .db "PS-X EXE"
    .dw 0
    .dw 0
    .dw 0x80010000
    .dw 0xFFFFFFFF
    .dw 0x80010000
    .dw ProgramEnd-ProgramStart
    .dw 0
    .dw 0
    .dw 0
    .dw 0
    .dw 0x801FFF00

    .org 0x80010000

ProgramStart:

; ============================================================
; Inicializacao da GPU
; ============================================================
    lui     t3, 0x{io_base:04X}                  ; IO_BASE (permanece fixo no resto do programa)

    li      t0, 0x00000000
    sw      t0, 0x{gpustat:04X}(t3)              ; Reset GPU
    li      t0, 0x03000000
    sw      t0, 0x{gpustat:04X}(t3)              ; Display Enable
    li      t0, 0x08000001
    sw      t0, 0x{gpustat:04X}(t3)              ; Display Mode 320x240 16bpp NTSC
    li      t0, 0x06C60260
    sw      t0, 0x{gpustat:04X}(t3)              ; H Display Range
    li      t0, 0x07042018
    sw      t0, 0x{gpustat:04X}(t3)              ; V Display Range

    li      t0, 0xE1000400
    sw      t0, 0x{gp0:04X}(t3)                  ; Texpage
    li      t0, 0xE3000000
    sw      t0, 0x{gp0:04X}(t3)                  ; Drawing Area TL
    li      t0, 0xE403BD3F
    sw      t0, 0x{gp0:04X}(t3)                  ; Drawing Area BR
    li      t0, 0xE5000000
    sw      t0, 0x{gp0:04X}(t3)                  ; Drawing Offset

    li      sp, 0x801FFF00

    li      s0, 0                       ; s0 = indice do frame atual
    li      s1, 0                       ; s1 = contador de VBlanks no frame atual

; ============================================================
; Loop principal de animacao
; ============================================================
MainLoop:
    jal     WaitVBlank
    nop

    li      t0, 0x02000000              ; Fill Rectangle, preto (limpa a tela)
    sw      t0, 0x{gp0:04X}(t3)
    li      t0, 0x00000000
    sw      t0, 0x{gp0:04X}(t3)
    li      t0, 0x00F00140              ; 320x240
    sw      t0, 0x{gp0:04X}(t3)
{grid_call}
    la      t1, FrameTable
    sll     t2, s0, 2
    addu    t1, t1, t2
    lw      t4, 0(t1)
    nop                                 ; load delay slot (R3000A): t4 so fica pronto na proxima instrucao
    jalr    t4                          ; desenha o frame atual (FrameNNNN)
    nop

    addiu   s1, s1, 1
    li      t5, {hold_vblanks}          ; quantos VBlanks cada frame fica visivel
    slt     t6, s1, t5
    bne     t6, zero, MainLoop
    nop

    li      s1, 0
    addiu   s0, s0, 1
    li      t5, {num_frames}
    slt     t6, s0, t5
    bne     t6, zero, MainLoop
    nop
    li      s0, 0
    j       MainLoop
    nop

; ============================================================
; Espera 1 VBlank via polling de I_STAT (bit0 = IRQ0 VBLANK)
; ============================================================
WaitVBlank:
WaitVBlankLoop:
    lw      t1, 0x{istat:04X}(t3)
    nop                                 ; load delay slot (R3000A): t1 so fica pronto na proxima instrucao
    andi    t1, t1, 0x0001
    beq     t1, zero, WaitVBlankLoop
    nop
    li      t1, 0xFFFFFFFE              ; ack: escreve 0 no bit0, 1 nos demais (sem alterar)
    sw      t1, 0x{istat:04X}(t3)
    jr      ra
    nop

; ============================================================
; Tabela de ponteiros para as sub-rotinas de cada frame
; ============================================================
FrameTable:
{frame_table}

{grid_subroutine}
"""

FOOTER_TEMPLATE = """
; ============================================================
; Fim (nunca deveria ser alcancado)
; ============================================================
InfLoop:
    j       InfLoop
    nop

    .align 2048
ProgramEnd:
    .close
"""


def build_full_program(frames: List[CapturedFrame], density: str = "low", mode: str = "polygon",
                        hold_vblanks: int = 6, exe_path: str = r"\RelPSX\FaceAnim.exe",
                        max_primitives_per_frame: Optional[int] = None,
                        max_points: Optional[int] = 48,
                        grid: bool = True, grid_step: int = 40,
                        grid_color: Tuple[int, int, int] = (60, 60, 60),
                        progress_cb=None) -> Tuple[str, dict]:
    """Gera o texto .asm completo a partir de uma lista de CapturedFrame.

    mode: 'polygon' (triangulos GPU coloridos, GP0(20h)) ou 'wireframe' (linhas GP0(40h)).
    max_points: teto de pontos de landmark usados (reduz o numero de poligonos; None = sem teto).
    grid: se True, desenha uma grade de referencia (GP0(40h)) por cima da tela do PS1,
          a cada `grid_step` pixels, para facilitar ver em que regiao da tela 320x240
          os poligonos do rosto estao caindo.
    Retorna (texto_asm, estatisticas).
    """
    if not frames:
        raise ValueError("Nenhum frame fornecido.")

    indices = select_landmark_indices(density, max_points=max_points)
    topology = build_topology(frames[0].landmarks_px, indices)

    if max_primitives_per_frame is not None and len(topology.triangles) > max_primitives_per_frame:
        raise ValueError(
            f"A triangulacao gerou {len(topology.triangles)} triangulos, acima do limite "
            f"de {max_primitives_per_frame}. Use density='minimal'/'low' ou reduza --max-points."
        )

    mapper = calibrate_mapper([frames[0].landmarks_px[i] for i in indices])

    emit_fn = emit_polygon_frame if mode == "polygon" else emit_wireframe_frame

    frame_bodies = []
    frame_table_lines = []
    total_primitives = 0
    for i, fr in enumerate(frames):
        body, n_prim = emit_fn(i, topology, fr, mapper)
        frame_bodies.append(body)
        frame_table_lines.append(f"    .dw Frame{i:04d}")
        total_primitives += n_prim
        if progress_cb:
            progress_cb(i + 1, len(frames))

    if grid:
        grid_subroutine_text, grid_lines_count = emit_grid_subroutine(step=grid_step, color=grid_color)
        grid_call_text = "    jal     DrawGrid\n    nop\n"
    else:
        grid_subroutine_text, grid_lines_count = "", 0
        grid_call_text = ""

    header = HEADER_TEMPLATE.format(
        exe_path=exe_path,
        io_base=IO_BASE_HI,
        gpustat=GPUSTAT_OFFSET,
        gp0=GP0_GP1_OFFSET,
        istat=ISTAT_OFFSET,
        hold_vblanks=hold_vblanks,
        num_frames=len(frames),
        frame_table="\n".join(frame_table_lines),
        grid_call=grid_call_text,
        grid_subroutine=grid_subroutine_text,
    )
    text = header + "\n".join(frame_bodies) + FOOTER_TEMPLATE

    stats = {
        "num_frames": len(frames),
        "landmarks_por_frame": len(indices),
        "primitivas_por_frame_media": total_primitives / len(frames),
        "modo": mode,
        "hold_vblanks": hold_vblanks,
        "grade": f"a cada {grid_step}px ({grid_lines_count} linhas)" if grid else "desativada",
        "tamanho_estimado_kb": round(len(text) / 1024, 1),
    }
    return text, stats