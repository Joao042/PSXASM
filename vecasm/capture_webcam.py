# -*- coding: utf-8 -*-
"""
capture_webcam.py
------------------
Abre a webcam, roda o MediaPipe Face Mesh em tempo real e permite capturar
uma sequência de frames (expressões faciais) para virarem uma animação de
polígonos no PS1. Rode este arquivo NA SUA MÁQUINA (precisa de webcam e de
uma janela gráfica — não funciona dentro de um terminal remoto/headless).

Controles na janela de preview:
    [ESPAÇO]  captura o frame atual (repita para cada expressão: neutro, sorriso, etc.)
    [A]       inicia captura automática/continua em intervalos regulares (ex.: piscar de olhos,
              fala, transicoes de expressao) — combine com target_frames=None para captura
              SEM LIMITE (infinita), parando so quando voce apertar Q.
    [Q]       finaliza a captura e gera o .asm com os frames já capturados
    [ESC]     cancela sem gerar nada

target_frames=None (ou <= 0) ativa o MODO INFINITO: nao ha um numero-alvo de
frames, a captura continua indefinidamente (manual ou automatica) ate o
usuario apertar Q. Util para gravar uma sequencia longa e livre de expressoes
sem precisar decidir com antecedencia quantos quadros vai ter a animacao.
Nesse modo, a cada N capturas o tamanho estimado do .asm final e impresso no
console, para o usuario decidir quando parar.

GRADE DE REFERENCIA (nesta janela de preview, NAO na tela do PS1): mostra um
retangulo com a mesma proporcao 4:3 da tela do PS1 (320x240) desenhado sobre a
imagem da webcam, subdividido numa grade de celulas, para o usuario ver ao
vivo se o rosto esta dentro da area que sera de fato usada — se algum ponto
do rosto sair do retangulo, ele fica vermelho e um aviso aparece na tela.
"""
from __future__ import annotations
import time
from typing import List, Optional, Tuple

from psx_face_core import CapturedFrame, SCREEN_W, SCREEN_H

# a cada quantos frames capturados (no modo infinito) mostramos uma estimativa
# de tamanho, para o usuario saber quando e melhor parar
_PROGRESS_REPORT_EVERY = 10
_BYTES_PER_TRIANGLE_ESTIMATE = 48   # ~4 palavras li/sw por triangulo, worst case


def _maybe_report_progress(captured: List[CapturedFrame], infinite: bool) -> None:
    """No modo infinito, a cada _PROGRESS_REPORT_EVERY quadros imprime uma
    estimativa grosseira do tamanho final do .asm, pra ajudar o usuario a
    decidir quando apertar Q."""
    if not infinite:
        return
    n = len(captured)
    if n == 0 or n % _PROGRESS_REPORT_EVERY != 0:
        return
    # estimativa grosseira: assume malha 'low' (~65 pontos -> ~110 triangulos)
    est_triangles_por_frame = 110
    est_bytes = n * est_triangles_por_frame * _BYTES_PER_TRIANGLE_ESTIMATE
    print(f"    [info] {n} quadros capturados ate agora | .asm estimado (density=low): "
          f"~{est_bytes / 1024:.0f} KB. Aperte Q quando quiser finalizar.")


def compute_safe_rect(frame_w: int, frame_h: int, margin_pct: float = 0.08) -> Tuple[int, int, int, int]:
    """Calcula, dentro da imagem da webcam, o maior retangulo com a mesma
    proporcao da tela do PS1 (320x240 = 4:3), centralizado e com uma margem.
    Retorna (x0, y0, x1, y1) em pixels da imagem da webcam."""
    target_ratio = SCREEN_W / SCREEN_H
    max_w = frame_w * (1 - 2 * margin_pct)
    max_h = frame_h * (1 - 2 * margin_pct)
    if max_w / max_h > target_ratio:
        rect_h = max_h
        rect_w = rect_h * target_ratio
    else:
        rect_w = max_w
        rect_h = rect_w / target_ratio
    x0 = (frame_w - rect_w) / 2
    y0 = (frame_h - rect_h) / 2
    return int(round(x0)), int(round(y0)), int(round(x0 + rect_w)), int(round(y0 + rect_h))


def _draw_ps1_area_grid(display, rect: Tuple[int, int, int, int], cols: int, rows: int, cv2) -> None:
    x0, y0, x1, y1 = rect
    cv2.rectangle(display, (x0, y0), (x1, y1), (0, 255, 255), 2)
    for i in range(1, cols):
        x = x0 + round((x1 - x0) * i / cols)
        cv2.line(display, (x, y0), (x, y1), (90, 90, 90), 1)
    for j in range(1, rows):
        y = y0 + round((y1 - y0) * j / rows)
        cv2.line(display, (x0, y), (x1, y), (90, 90, 90), 1)


def capture_frames(camera_index: int = 0, target_frames: Optional[int] = 8, mirror: bool = True,
                    auto_interval: float = 0.35, window_name: str = "Face -> PSX Poligonos",
                    show_grid: bool = True, grid_cols: int = 8, grid_rows: int = 6,
                    safe_margin_pct: float = 0.08) -> List[CapturedFrame]:
    try:
        import cv2
    except ImportError as e:
        raise SystemExit("Falta o pacote 'opencv-python'. Instale com:\n"
                          "    pip install opencv-python --break-system-packages") from e
    try:
        import mediapipe as mp
    except ImportError as e:
        raise SystemExit(
            "Falta o pacote 'mediapipe'. Instale uma versao que ainda tenha a API 'solutions'\n"
            "(a partir do mediapipe 0.10.30 essa API foi removida), ex.:\n"
            "    pip install \"mediapipe<0.10.30\" --break-system-packages"
        ) from e

    if not hasattr(mp, "solutions"):
        raise SystemExit(
            "Sua versao do mediapipe nao tem mais a API 'solutions' (removida a partir da\n"
            "0.10.30). Reinstale uma versao compativel, ex.:\n"
            "    pip install \"mediapipe<0.10.30\" --break-system-packages"
        )

    face_mesh = mp.solutions.face_mesh.FaceMesh(
        static_image_mode=False,
        max_num_faces=1,
        refine_landmarks=False,
        min_detection_confidence=0.5,
        min_tracking_confidence=0.5,
    )

    cap = cv2.VideoCapture(camera_index)
    if not cap.isOpened():
        raise SystemExit(f"Nao foi possivel abrir a camera de indice {camera_index}.")

    infinite = target_frames is None or target_frames <= 0

    captured: List[CapturedFrame] = []
    auto_mode = False
    next_auto_time = 0.0

    if infinite:
        print("Captura iniciada em MODO INFINITO (sem limite de quadros).")
        print("ESPACO=capturar | A=auto-continuo | Q=finalizar e gerar | ESC=cancelar")
    else:
        print(f"Captura iniciada (alvo: {target_frames} quadros).")
        print("ESPACO=capturar | A=auto | Q=finalizar | ESC=cancelar")

    try:
        while True:
            ok, frame = cap.read()
            if not ok:
                print("Falha ao ler frame da camera.")
                break
            if mirror:
                frame = cv2.flip(frame, 1)

            rgb = cv2.cvtColor(frame, cv2.COLOR_BGR2RGB)
            results = face_mesh.process(rgb)

            display = frame.copy()
            h, w = frame.shape[:2]
            safe_rect = compute_safe_rect(w, h, margin_pct=safe_margin_pct)
            if show_grid:
                _draw_ps1_area_grid(display, safe_rect, grid_cols, grid_rows, cv2)

            landmarks_px = None
            out_of_bounds = False
            if results.multi_face_landmarks:
                lm = results.multi_face_landmarks[0]
                landmarks_px = [(p.x * w, p.y * h) for p in lm.landmark]
                rx0, ry0, rx1, ry1 = safe_rect
                for (x, y) in landmarks_px:
                    inside = rx0 <= x <= rx1 and ry0 <= y <= ry1
                    if not inside:
                        out_of_bounds = True
                    color = (0, 255, 0) if inside else (0, 0, 255)
                    cv2.circle(display, (int(x), int(y)), 1, color, -1)
                if out_of_bounds:
                    cv2.putText(display, "ATENCAO: rosto ultrapassa a area da tela do PS1!",
                                (10, 30), cv2.FONT_HERSHEY_SIMPLEX, 0.65, (0, 0, 255), 2)
            else:
                cv2.putText(display, "Rosto nao detectado", (10, 30),
                            cv2.FONT_HERSHEY_SIMPLEX, 0.7, (0, 0, 255), 2)

            status = f"Capturados: {len(captured)}" + ("  (infinito)" if infinite else f"/{target_frames}")
            if auto_mode:
                status += "  [AUTO]"
            cv2.putText(display, status, (10, display.shape[0] - 40),
                        cv2.FONT_HERSHEY_SIMPLEX, 0.6, (255, 255, 0), 2)
            cv2.putText(display, "ESPACO=capturar  A=auto  Q=finalizar  ESC=cancelar",
                        (10, display.shape[0] - 15), cv2.FONT_HERSHEY_SIMPLEX, 0.5, (255, 255, 255), 1)
            cv2.imshow(window_name, display)

            key = cv2.waitKey(1) & 0xFF
            now = time.time()

            if auto_mode and landmarks_px is not None and now >= next_auto_time:
                captured.append(CapturedFrame(landmarks_px=landmarks_px, image_bgr=frame.copy(),
                                               label=f"auto_{len(captured)}"))
                next_auto_time = now + auto_interval
                print(f"[auto] frame {len(captured)} capturado")
                _maybe_report_progress(captured, infinite)
                if not infinite and len(captured) >= target_frames:
                    break

            if key == 27:  # ESC
                raise SystemExit("Captura cancelada pelo usuario.")
            elif key == ord(' ') and landmarks_px is not None:
                captured.append(CapturedFrame(landmarks_px=landmarks_px, image_bgr=frame.copy(),
                                               label=f"manual_{len(captured)}"))
                print(f"[manual] frame {len(captured)} capturado")
                _maybe_report_progress(captured, infinite)
                if not infinite and len(captured) >= target_frames:
                    break
            elif key in (ord('a'), ord('A')):
                auto_mode = True
                next_auto_time = now
                print("Captura automatica iniciada" + (" (sem limite, Q para parar)..." if infinite else "..."))
            elif key in (ord('q'), ord('Q')):
                break
    finally:
        cap.release()
        cv2.destroyAllWindows()
        face_mesh.close()

    if not captured:
        raise SystemExit("Nenhum frame com rosto detectado foi capturado.")

    return captured