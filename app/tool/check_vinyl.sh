#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cat > "$work/Check.java" <<'JAVA'
class Check {
    public static void main(String[] args) {
        short[] pcm = VinylTransport.demo(0);
        short[] out = new short[240];
        VinylTransport t = new VinylTransport(pcm);
        t.select(15);
        t.play(true);
        t.render(out);
        assert out[125] == pcm[360125];
        t.seek(-100);
        t.render(out);
        assert out[125] == pcm[360115];
        t.render(out);
        for (short v : out) assert v == 0;
        t.release();
        for (int i = 0; i < 3000; i++) t.render(out);
        assert t.position() == 0 && !t.playing();
        t.seek(Integer.MAX_VALUE);
        t.release();
        assert t.position() == VinylTransport.LENGTH - 1 && !t.playing();
        System.out.println("Vinyl transport passed");
    }
}
JAVA
sed '1d' android/app/src/main/java/so/kyron/app/VinylTransport.java >> "$work/Check.java"
java -ea "$work/Check.java"
