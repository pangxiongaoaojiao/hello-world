const EMOTIONS = [
  { key: "happy", label: "开心", emoji: "😄" },
  { key: "bored", label: "无聊", emoji: "🥱" },
  { key: "depressed", label: "郁闷", emoji: "😞" },
  { key: "anxious", label: "紧张", emoji: "😰" },
  { key: "relaxed", label: "放松", emoji: "😌" },
];

const video = document.querySelector("#video");
const canvas = document.querySelector("#canvas");
const ctx = canvas.getContext("2d", { willReadFrequently: true });
const currentEmotionEl = document.querySelector("#currentEmotion");
const confidenceEl = document.querySelector("#confidence");
const trendList = document.querySelector("#trendList");
const hintEl = document.querySelector("#cameraHint");
const startBtn = document.querySelector("#startBtn");
const stopBtn = document.querySelector("#stopBtn");

let stream;
let timer;
let prevGrayMean = null;
const trend = [];

function estimateEmotion() {
  ctx.drawImage(video, 0, 0, canvas.width, canvas.height);
  const frame = ctx.getImageData(0, 0, canvas.width, canvas.height).data;

  let brightness = 0;
  for (let i = 0; i < frame.length; i += 16) {
    brightness += (frame[i] + frame[i + 1] + frame[i + 2]) / 3;
  }
  const sampleCount = frame.length / 16;
  const grayMean = brightness / sampleCount;

  const motion = prevGrayMean === null ? 0 : Math.abs(grayMean - prevGrayMean);
  prevGrayMean = grayMean;

  // 仅用于演示：用亮度+动态变化模拟“行为特征”
  let picked;
  if (motion > 14) picked = EMOTIONS[3];
  else if (motion > 7) picked = EMOTIONS[0];
  else if (grayMean < 70) picked = EMOTIONS[2];
  else if (grayMean > 150) picked = EMOTIONS[4];
  else picked = EMOTIONS[1];

  const confidence = Math.max(0.56, Math.min(0.95, 0.56 + (motion / 20) * 0.3 + Math.random() * 0.12));
  return { ...picked, confidence, time: new Date().toLocaleTimeString("zh-CN") };
}

function renderPrediction(p) {
  currentEmotionEl.textContent = `${p.emoji} ${p.label}`;
  confidenceEl.textContent = `置信度：${Math.round(p.confidence * 100)}%`;

  trend.unshift(p);
  if (trend.length > 8) trend.pop();

  trendList.innerHTML = trend
    .map((item) => `<li>${item.time} · ${item.emoji} ${item.label} · ${Math.round(item.confidence * 100)}%</li>`)
    .join("");
}

async function start() {
  try {
    stream = await navigator.mediaDevices.getUserMedia({
      video: { facingMode: "environment", width: { ideal: 1280 }, height: { ideal: 720 } },
      audio: false,
    });
    video.srcObject = stream;
    await video.play();

    timer = setInterval(() => {
      if (video.readyState >= 2) renderPrediction(estimateEmotion());
    }, 1100);

    startBtn.disabled = true;
    stopBtn.disabled = false;
    hintEl.textContent = "正在识别中（演示版算法，非医学结论）。";
  } catch (err) {
    hintEl.textContent = `摄像头启动失败：${err.message}`;
  }
}

function stop() {
  clearInterval(timer);
  timer = null;
  prevGrayMean = null;

  if (stream) {
    stream.getTracks().forEach((track) => track.stop());
    stream = undefined;
  }
  video.srcObject = null;
  startBtn.disabled = false;
  stopBtn.disabled = true;
  hintEl.textContent = "已停止识别。";
}

startBtn.addEventListener("click", start);
stopBtn.addEventListener("click", stop);

if ("serviceWorker" in navigator) {
  navigator.serviceWorker.register("./sw.js").catch(() => {
    // 忽略 SW 失败，不影响主流程
  });
}
