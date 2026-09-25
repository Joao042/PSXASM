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
    [A]       inicia captura automática em intervalos regulares (ex.: para um piscar de olhos)
    [Q]       finaliza a captura e gera o .asm com os frames já capturados
    [ESC]     cancela sem gerar nada
"""
from __future__ import annotations
import time
from typing import List

from psx_face_core import CapturedFrame


def capture_frames(camera_index: int = 0, target_frames: int = 8, mirror: bool = True,
                    auto_interval: float = 0.35, window_name: str = "Face -> PSX Poligonos") -> List[CapturedFrame]:
    try:
        import cv2
    except ImportError as e:
        raise SystemExit("Falta o pacote 'opencv-python'. Instale com:\n"
                          "    pip install opencv-python --break-system-packages") from e
    try:
        import mediapipe as mp
    except ImportError as e:
        raise SystemExit("Falta o pacote 'mediapipe'. Instale com:\n"
                          "    pip install mediapipe --break-system-packages") from e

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

    captured: List[CapturedFrame] = []
    auto_mode = False
    next_auto_time = 0.0

    print("Captura iniciada. ESPACO=capturar | A=auto | Q=finalizar | ESC=cancelar")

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
            landmarks_px = None
            if results.multi_face_landmarks:
                lm = results.multi_face_landmarks[0]
                h, w = frame.shape[:2]
                landmarks_px = [(p.x * w, p.y * h) for p in lm.landmark]
                for (x, y) in landmarks_px:
                    cv2.circle(display, (int(x), int(y)), 1, (0, 255, 0), -1)
            else:
                cv2.putText(display, "Rosto nao detectado", (10, 30),
                            cv2.FONT_HERSHEY_SIMPLEX, 0.7, (0, 0, 255), 2)

            status = f"Capturados: {len(captured)}/{target_frames}"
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
                if len(captured) >= target_frames:
                    break

            if key == 27:  # ESC
                raise SystemExit("Captura cancelada pelo usuario.")
            elif key == ord(' ') and landmarks_px is not None:
                captured.append(CapturedFrame(landmarks_px=landmarks_px, image_bgr=frame.copy(),
                                               label=f"manual_{len(captured)}"))
                print(f"[manual] frame {len(captured)} capturado")
                if len(captured) >= target_frames:
                    break
            elif key in (ord('a'), ord('A')):
                auto_mode = True
                next_auto_time = now
                print("Captura automatica iniciada...")
            elif key in (ord('q'), ord('Q')):
                break
    finally:
        cap.release()
        cv2.destroyAllWindows()
        face_mesh.close()

    if not captured:
        raise SystemExit("Nenhum frame com rosto detectado foi capturado.")

    return captured
