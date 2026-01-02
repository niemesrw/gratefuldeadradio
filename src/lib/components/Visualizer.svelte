<script lang="ts">
  import { playerState } from '$lib/stores/playerState.svelte';
  import { onMount } from 'svelte';

  let canvas: HTMLCanvasElement;
  let audioContext: AudioContext | null = null;
  let analyser: AnalyserNode | null = null;
  let dataArray: Uint8Array;
  let animationId: number;
  let isConnected = false;

  // Colors inspired by Grateful Dead / psychedelic art
  const colors = [
    '#e63946', '#f4a261', '#e9c46a', '#2a9d8f', '#264653',
    '#9b5de5', '#f15bb5', '#00bbf9', '#00f5d4', '#fee440'
  ];

  onMount(() => {
    const ctx = canvas.getContext('2d');
    if (!ctx) return;

    function connectAudio() {
      if (isConnected) return;

      // Find the audio element created by audioPlayer
      const audio = document.querySelector('audio');
      if (!audio) return;

      try {
        audioContext = new AudioContext();
        analyser = audioContext.createAnalyser();
        analyser.fftSize = 256;

        const source = audioContext.createMediaElementSource(audio);
        source.connect(analyser);
        analyser.connect(audioContext.destination);

        dataArray = new Uint8Array(analyser.frequencyBinCount);
        isConnected = true;
      } catch (e) {
        // Audio might already be connected, that's ok
        console.log('Visualizer: Could not connect to audio', e);
      }
    }

    function draw() {
      if (!ctx) return;

      const width = canvas.width;
      const height = canvas.height;

      // Clear with fade effect for trails
      ctx.fillStyle = 'rgba(26, 26, 46, 0.2)';
      ctx.fillRect(0, 0, width, height);

      if (analyser && playerState.isPlaying) {
        analyser.getByteFrequencyData(dataArray);

        const barCount = 32;
        const barWidth = width / barCount;
        const step = Math.floor(dataArray.length / barCount);

        for (let i = 0; i < barCount; i++) {
          const value = dataArray[i * step];
          const percent = value / 255;
          const barHeight = percent * height * 0.8;

          // Create gradient effect
          const hue = (i / barCount) * 360 + (Date.now() / 50) % 360;
          ctx.fillStyle = `hsl(${hue}, 80%, ${50 + percent * 30}%)`;

          // Draw bar from bottom
          const x = i * barWidth;
          const y = height - barHeight;

          // Rounded bars
          ctx.beginPath();
          ctx.roundRect(x + 2, y, barWidth - 4, barHeight, 4);
          ctx.fill();

          // Mirror reflection
          ctx.fillStyle = `hsla(${hue}, 80%, ${50 + percent * 30}%, 0.3)`;
          ctx.beginPath();
          ctx.roundRect(x + 2, height, barWidth - 4, barHeight * 0.3, 4);
          ctx.fill();
        }
      } else {
        // Idle animation - gentle waves
        const time = Date.now() / 1000;
        const waveCount = 5;

        for (let w = 0; w < waveCount; w++) {
          ctx.beginPath();
          ctx.strokeStyle = `hsla(${w * 60 + time * 20}, 70%, 50%, ${0.3 - w * 0.05})`;
          ctx.lineWidth = 2;

          for (let x = 0; x <= width; x += 5) {
            const y = height / 2 +
              Math.sin(x * 0.02 + time * 2 + w) * 15 +
              Math.sin(x * 0.01 + time * 1.5) * 10;

            if (x === 0) {
              ctx.moveTo(x, y);
            } else {
              ctx.lineTo(x, y);
            }
          }
          ctx.stroke();
        }
      }

      animationId = requestAnimationFrame(draw);
    }

    // Try to connect when playing starts
    const checkInterval = setInterval(() => {
      if (playerState.isPlaying && !isConnected) {
        connectAudio();
      }
    }, 500);

    // Handle resize
    function resize() {
      const rect = canvas.getBoundingClientRect();
      canvas.width = rect.width * window.devicePixelRatio;
      canvas.height = rect.height * window.devicePixelRatio;
      ctx.scale(window.devicePixelRatio, window.devicePixelRatio);
    }

    resize();
    window.addEventListener('resize', resize);
    draw();

    return () => {
      cancelAnimationFrame(animationId);
      clearInterval(checkInterval);
      window.removeEventListener('resize', resize);
      if (audioContext) {
        audioContext.close();
      }
    };
  });
</script>

<div class="visualizer">
  <canvas bind:this={canvas}></canvas>
</div>

<style>
  .visualizer {
    width: 100%;
    height: 80px;
    margin: 1rem 0;
    border-radius: var(--border-radius);
    overflow: hidden;
    background: rgba(0, 0, 0, 0.3);
  }

  canvas {
    width: 100%;
    height: 100%;
    display: block;
  }
</style>
