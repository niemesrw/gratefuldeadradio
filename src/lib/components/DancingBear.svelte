<script lang="ts">
  import { playerState } from '$lib/stores/playerState.svelte';

  // Classic GD bear colors
  const colors = ['#e63946', '#f4a261', '#e9c46a', '#2a9d8f', '#264653'];

  // Pick color based on track identifier to avoid infinite loops
  function getColorIndex(): number {
    const id = playerState.nowPlaying?.show.identifier || '';
    let hash = 0;
    for (let i = 0; i < id.length; i++) {
      hash = ((hash << 5) - hash) + id.charCodeAt(i);
    }
    return Math.abs(hash) % colors.length;
  }
</script>

<div class="bear-container" class:dancing={playerState.isPlaying}>
  <!-- Classic Grateful Dead Dancing Bear - profile view, marching pose -->
  <svg class="bear" viewBox="0 0 100 130" xmlns="http://www.w3.org/2000/svg" style="--bear-color: {colors[getColorIndex()]}">
    <!-- Back leg -->
    <ellipse class="back-leg" cx="65" cy="115" rx="12" ry="14" fill="var(--bear-color)"/>

    <!-- Body - oval tilted back -->
    <ellipse cx="50" cy="70" rx="28" ry="35" fill="var(--bear-color)" transform="rotate(-10 50 70)"/>

    <!-- Front leg (lifted) -->
    <ellipse class="front-leg" cx="35" cy="105" rx="11" ry="14" fill="var(--bear-color)"/>

    <!-- Back arm (down) -->
    <ellipse class="back-arm" cx="70" cy="55" rx="10" ry="18" fill="var(--bear-color)" transform="rotate(30 70 55)"/>

    <!-- Head -->
    <ellipse cx="38" cy="28" rx="22" ry="20" fill="var(--bear-color)" transform="rotate(-15 38 28)"/>

    <!-- Raised arm (front) -->
    <g class="raised-arm">
      <ellipse cx="25" cy="45" rx="10" ry="22" fill="var(--bear-color)" transform="rotate(-45 25 45)"/>
      <!-- Hand/paw -->
      <circle cx="12" cy="28" r="8" fill="var(--bear-color)"/>
    </g>

    <!-- Ear -->
    <ellipse cx="52" cy="8" rx="10" ry="9" fill="var(--bear-color)"/>
    <ellipse cx="52" cy="8" rx="5" ry="5" fill="#1a1a2e"/>

    <!-- Snout -->
    <ellipse cx="22" cy="32" rx="10" ry="8" fill="#f8f9fa"/>
    <ellipse cx="18" cy="30" rx="4" ry="3" fill="#1a1a2e"/>

    <!-- Eye -->
    <circle cx="32" cy="22" r="4" fill="#1a1a2e"/>
    <circle cx="33" cy="21" r="1.5" fill="#fff"/>

    <!-- Smile -->
    <path d="M 18 36 Q 24 42 30 38" stroke="#1a1a2e" stroke-width="2" fill="none" stroke-linecap="round"/>
  </svg>
</div>

<style>
  .bear-container {
    display: flex;
    justify-content: center;
    padding: 0.5rem 0;
  }

  .bear {
    width: 70px;
    height: 91px;
    filter: drop-shadow(0 4px 8px rgba(0, 0, 0, 0.3));
    transition: --bear-color 0.5s ease;
  }

  /* Dancing animations - the classic GD bear march */
  .dancing .bear {
    animation: march 0.4s ease-in-out infinite;
  }

  .dancing .raised-arm {
    animation: wave 0.4s ease-in-out infinite;
    transform-origin: 25px 60px;
  }

  .dancing .front-leg {
    animation: step-front 0.4s ease-in-out infinite;
    transform-origin: 35px 95px;
  }

  .dancing .back-leg {
    animation: step-back 0.4s ease-in-out infinite;
    transform-origin: 65px 100px;
  }

  .dancing .back-arm {
    animation: swing-arm 0.4s ease-in-out infinite;
    transform-origin: 70px 45px;
  }

  @keyframes march {
    0%, 100% {
      transform: translateY(0) rotate(-3deg);
    }
    50% {
      transform: translateY(-6px) rotate(3deg);
    }
  }

  @keyframes wave {
    0%, 100% {
      transform: rotate(-5deg);
    }
    50% {
      transform: rotate(10deg);
    }
  }

  @keyframes step-front {
    0%, 100% {
      transform: translateY(0) rotate(10deg);
    }
    50% {
      transform: translateY(-12px) rotate(-15deg);
    }
  }

  @keyframes step-back {
    0%, 100% {
      transform: translateY(-8px) rotate(-10deg);
    }
    50% {
      transform: translateY(0) rotate(5deg);
    }
  }

  @keyframes swing-arm {
    0%, 100% {
      transform: rotate(35deg);
    }
    50% {
      transform: rotate(20deg);
    }
  }

  /* Idle state - gentle sway */
  .bear-container:not(.dancing) .bear {
    animation: idle-sway 2s ease-in-out infinite;
  }

  @keyframes idle-sway {
    0%, 100% {
      transform: rotate(-2deg);
    }
    50% {
      transform: rotate(2deg);
    }
  }
</style>
