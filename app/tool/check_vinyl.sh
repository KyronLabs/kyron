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
        t.jump(240000);
        t.scratch(242000, 3000);
        t.render(out);
        assert t.position() > 240000;
        int forward = t.position() - 240000;
        t.scratch(238000, -3000);
        t.render(out);
        assert t.position() < 240000 + forward && t.position() > 240000;
        for (int i = 0; i < 40; i++) t.render(out);
        for (short v : out) assert v == 0;
        t.release();
        assert t.position() == 238000;
        System.out.println("Vinyl transport passed");
    }
}
JAVA
sed '1d' android/app/src/main/java/so/kyron/app/VinylTransport.java >> "$work/Check.java"
java -ea "$work/Check.java"
