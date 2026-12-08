#!/usr/bin/env python3
"""Display ZeroOne's local MJPEG camera stream with OpenCV."""

import argparse
import sys

import cv2
import numpy as np
import requests


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "url",
        help="Phone stream URL, for example http://192.168.1.20:8080/stream",
    )
    args = parser.parse_args()

    try:
        with requests.get(args.url, stream=True, timeout=(5, 15)) as response:
            response.raise_for_status()
            buffer = bytearray()
            print("Press q in the video window to stop.")
            for chunk in response.iter_content(chunk_size=16_384):
                if not chunk:
                    continue
                buffer.extend(chunk)
                while True:
                    start = buffer.find(b"\xff\xd8")
                    if start < 0:
                        if len(buffer) > 1:
                            del buffer[:-1]
                        break
                    end = buffer.find(b"\xff\xd9", start + 2)
                    if end < 0:
                        if start:
                            del buffer[:start]
                        break
                    jpeg = bytes(buffer[start : end + 2])
                    del buffer[: end + 2]
                    frame = cv2.imdecode(
                        np.frombuffer(jpeg, dtype=np.uint8),
                        cv2.IMREAD_COLOR,
                    )
                    if frame is None:
                        continue
                    cv2.imshow("ZeroOne phone camera", frame)
                    if cv2.waitKey(1) & 0xFF == ord("q"):
                        return 0
    except requests.RequestException as error:
        print(f"Stream request failed: {error}", file=sys.stderr)
        return 1
    finally:
        cv2.destroyAllWindows()

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
