import subprocess, sys, argparse
from pathlib import Path

def ensure_ffmpeg():
    try:
        subprocess.run(["ffmpeg","-version"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=True)
        return "ffmpeg"
    except Exception:
        pass
    try:
        import imageio_ffmpeg
        return imageio_ffmpeg.get_ffmpeg_exe()
    except Exception:
        pass
    print("[ts2mp3] Installing imageio-ffmpeg...")
    subprocess.run([sys.executable,"-m","pip","install","--quiet","imageio-ffmpeg"], check=True)
    import imageio_ffmpeg
    return imageio_ffmpeg.get_ffmpeg_exe()

def convert_one(ffmpeg, src, dst, bitrate=None, quality=2):
    dst.parent.mkdir(parents=True, exist_ok=True)
    cmd = [ffmpeg,"-y","-i",str(src),"-vn"]
    if bitrate:
        cmd += ["-c:a","libmp3lame","-b:a",bitrate]
    else:
        cmd += ["-c:a","libmp3lame","-q:a",str(quality)]
    cmd += [str(dst)]
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("folder")
    ap.add_argument("--bitrate", default=None)
    ap.add_argument("--quality", type=int, default=2)
    a = ap.parse_args()
    folder = Path(a.folder)
    if not folder.is_dir():
        print("[ts2mp3] Not a folder:", folder); sys.exit(1)
    ff = ensure_ffmpeg()
    print("[ts2mp3] ffmpeg:", ff)
    files = sorted(folder.rglob("*.ts"))
    if not files:
        print("[ts2mp3] No .ts files in", folder); sys.exit(0)
    print("[ts2mp3] Found:", len(files))
    ok = 0
    for i, src in enumerate(files, 1):
        dst = src.with_suffix(".mp3")
        if dst.exists() and dst.stat().st_size > 0:
            print(f"[{i}/{len(files)}] Skipped (already exists): {dst.name}")
            ok += 1
            continue
        try:
            print(f"[{i}/{len(files)}] {src.name} -> {dst.name}")
            convert_one(ff, src, dst, a.bitrate, a.quality)
            ok += 1
        except Exception as e:
            print(f"[{i}/{len(files)}] ERROR {src.name}: {e}")
    print("[ts2mp3] Done:", ok, "of", len(files))

if __name__ == "__main__":
    main()
