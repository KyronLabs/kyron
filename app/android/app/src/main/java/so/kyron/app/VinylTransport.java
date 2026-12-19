package so.kyron.app;

// Single-owner PCM transport. The mixer thread consumes the latest gesture
// position every 10 ms. Scratch speed and direction come from sample travel.
final class VinylTransport {
    static final int RATE = 24000;
    static final int LENGTH = RATE * 30;
    private final short[] pcm;
    private int start, cursor, target;
    private boolean running, touching;

    VinylTransport(short[] pcm) {
        if (pcm.length < LENGTH) throw new IllegalArgumentException("Short recording");
        this.pcm = pcm;
    }

    private double speed, requested, head, filtered;
    private int held;
    private boolean scratching;

    synchronized void scratch(int sample, int milliRate) {
        if (!scratching) {
            head = cursor;
            speed = filtered = 0;
        }
        seek(sample);
        scratching = true;
        double raw = milliRate / 1000.0;
        // Soft saturation limits excessive reverse pitch without quantising slow turns.
        requested = raw < 0 ? 1.22 * Math.tanh(raw * .56) : 2.2 * Math.tanh(raw / 2.2);
        if (requested * speed < 0) speed = 0;
        held = 0;
    }

    synchronized void jump(int sample) {
        cursor = target = Math.max(0, Math.min(LENGTH - 1, sample));
        touching = scratching = false;
    }

    synchronized void select(int seconds) {
        start = Math.min(pcm.length - LENGTH, Math.max(0, seconds) * RATE);
        cursor = target = 0;
        running = touching = scratching = false;
    }

    synchronized void play(boolean value) {
        running = value;
        touching = scratching = false;
    }

    synchronized void seek(int sample) {
        touching = true;
        target = Math.max(0, Math.min(LENGTH - 1, sample));
    }

    synchronized void release() {
        if (touching) cursor = target;
        touching = scratching = false;
    }

    synchronized boolean active() { return running || touching; }
    synchronized int position() { return cursor; }
    synchronized boolean playing() { return running; }

    synchronized void render(short[] out) {
        if (scratching) {
            for (int i = 0; i < out.length; i++) {
                if (++held > RATE / 30) requested = 0;
                speed += (requested - speed) * (requested == 0 ? .0016 : .004);
                // Gently follow the stylus, never chase a stale target after reversal.
                double gap = target - head;
                double step = speed;
                if (gap * speed > 0) step *= 1 + Math.min(.12, Math.abs(gap) / RATE);
                head = Math.max(0, Math.min(LENGTH - 1, head + step));
                int at = (int) head;
                double value = pcm[start + at] + (head - at) *
                        (pcm[start + Math.min(LENGTH - 1, at + 1)] - pcm[start + at]);
                filtered += (value - filtered) * (speed < 0 ? .34 : .68);
                out[i] = (short) (filtered * Math.min(1, Math.abs(speed) * 6));
            }
            cursor = (int) head;
            return;
        }
        int delta = touching ? target - cursor : running ? out.length : 0;
        int limit = 6 * out.length;
        delta = Math.max(-limit, Math.min(limit, delta));
        for (int i = 0; i < out.length; i++) {
            int index = cursor + delta * i / out.length;
            out[i] = delta == 0 || index >= LENGTH ? 0 : pcm[start + index];
        }
        cursor += delta;
        if (cursor >= LENGTH) select(start / RATE);
    }

    // Original instrumental fixtures. No catalogue calls or third-party samples.
    static short[] demo(int song) {
        short[] data = new short[45 * RATE];
        int[] notes = song == 0 ? new int[]{57,64,68,71,64,61,59,64}
                : new int[]{60,67,63,70,65,60,58,55};
        for (int i = 0; i < data.length; i++) {
            double time = i / (double) RATE;
            double beat = time * (song == 0 ? 3.2 : 4.0);
            int step = (int) beat;
            double t = beat - step;
            double phase = 2 * Math.PI * time * 440 *
                    Math.pow(2, (notes[step % notes.length] - 69) / 12.0);
            double bell = (Math.sin(phase) + .3 * Math.sin(2 * phase)) *
                    Math.sin(Math.PI * t) * Math.exp(-2 * t);
            double kick = step % 2 == 0 ? Math.sin(110 * t - 40 * t * t) * Math.exp(-9 * t) : 0;
            data[i] = (short) (14000 * bell + 8500 * kick);
        }
        return data;
    }
}
