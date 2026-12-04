// Tiny synthesized sound effects (Web Audio, no audio files).
// Mute state lives in localStorage and as a class on <html> so page morphs don't touch it.

const KEY = "poker:muted"
let ctx

export const isMuted = () => localStorage.getItem(KEY) === "1"

export function setMuted(muted) {
  localStorage.setItem(KEY, muted ? "1" : "0")
  document.documentElement.classList.toggle("muted", muted)
}

function audio() {
  ctx ||= new AudioContext()
  if (ctx.state === "suspended") ctx.resume()
  return ctx
}

function tone(freq, duration, { type = "sine", gain = 0.12, delay = 0, slideTo } = {}) {
  const ac = audio()
  const start = ac.currentTime + delay
  const osc = ac.createOscillator()
  const vol = ac.createGain()
  osc.type = type
  osc.frequency.setValueAtTime(freq, start)
  if (slideTo) osc.frequency.exponentialRampToValueAtTime(slideTo, start + duration)
  vol.gain.setValueAtTime(gain, start)
  vol.gain.exponentialRampToValueAtTime(0.0001, start + duration)
  osc.connect(vol).connect(ac.destination)
  osc.start(start)
  osc.stop(start + duration)
}

function noise(duration, gain = 0.2) {
  const ac = audio()
  const buffer = ac.createBuffer(1, ac.sampleRate * duration, ac.sampleRate)
  const data = buffer.getChannelData(0)
  for (let i = 0; i < data.length; i++) data[i] = (Math.random() * 2 - 1) * (1 - i / data.length) ** 2
  const src = ac.createBufferSource()
  const vol = ac.createGain()
  vol.gain.value = gain
  src.buffer = buffer
  src.connect(vol).connect(ac.destination)
  src.start()
}

const effects = {
  pop: () => tone(520, 0.08, { type: "triangle", slideTo: 780 }),
  tick: () => tone(880, 0.09, { type: "square", gain: 0.05 }),
  reveal: () => [523, 659, 784].forEach((f, i) => tone(f, 0.25, { delay: i * 0.07 })),
  fanfare: () => [523, 659, 784, 1047, 784, 1047].forEach((f, i) => tone(f, 0.22, { type: "triangle", delay: i * 0.1 })),
  whoosh: () => tone(300, 0.35, { type: "sawtooth", gain: 0.03, slideTo: 900 }),
  splat: () => noise(0.25),
  alarm: () => [0, 0.25, 0.5].forEach((d) => tone(990, 0.15, { type: "square", gain: 0.06, delay: d }))
}

export function play(name) {
  if (isMuted()) return
  try { effects[name]?.() } catch { /* audio not available: stay silent */ }
}
