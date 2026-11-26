---
name: lp-director
description: Condução criativa e técnica para criação de Landing Pages anti-slop, geração de Prompt Packs para Nano Banana Pro e Veo 3 via Google Flow, e integração de assets em Next.js 14.
---

# LP Director — Condução Criativa de Landing Pages & Assets Visuais

Esta skill transforma o Antigravity em um **Diretor Criativo e Técnico de Landing Pages**, eliminando o "AI Slop" e conduzindo o usuário na geração de assets ultra-cinematográficos no **Nano Banana Pro** e **Veo 3** via Google Flow, além de estruturar o código Next.js 14 / Tailwind / shadcn de alta performance.

---

## Fluxo de Condução Operacional

```
[1. Briefing do Usuário]
         ↓
[2. Concepção & Direção de Arte] (Paleta, Arquétipo, Iluminação, sem Slop)
         ↓
[3. Emissão do Prompt Pack] (Nano Banana Pro + Veo 3 formatados para o Flow)
         ↓
[4. Execução pelo Usuário] (Roda no Flow e salva em projects/<lp>/public/assets/)
         ↓
[5. Implementação Next.js 14] (Hero com video background, poster, overlay WCAG)
         ↓
[6. Auditoria Impeccable] (Typeset, Adapt, Harden, Polish)
```

---

## 1. Concepção & Direção de Arte (Anti-Slop)

Antes de gerar qualquer código ou prompt:
- **Defina o Arquétipo Visual:** Ex: *Industrial Monolith*, *Tactile FinTech*, *Bio-Synthetic Luxury*, *Deep Space Brutalism*.
- **Hierarquia de Cores & Superfícies:**
  - Base: `zinc-950` ou `slate-950` (nunca `#000000` absoluto sem elevação).
  - Camada de Superfície: `zinc-900/60` com borda de 1px `border-white/10`.
  - Luz de Acento: Cor única monocromática quente (ex: âmbar sutil, esmeralda escuro ou titânio reflexivo), **nunca** o clichê violeta/rosa neon.
- **Consultas de Referência:**
  - `shoogle.dev` para blocos prontos de shadcn/ui.
  - `21st.dev` e `ui.aceternity.com` para micro-interações.
  - `dark.design` para contraste de superfícies.

---

## 2. O Prompt Pack para Google Flow

Sempre que uma nova LP for criada, entregue ao usuário um bloco formatado com os dois prompts a seguir:

### A. Prompt para Nano Banana Pro (Key Visual / Poster do Vídeo)
O Nano Banana Pro destaca-se pela fidelidade de renderização 4K, micro-texturas e renderização impecável de tipografia/rótulos.

**Estrutura do Prompt:**
```text
[Sujeito Principal / Produto] + [Materiais e Acabamentos Físicos] + [Ambiente e Profundidade de Campo] + [Iluminação Volumétrica e Direção de Luz] + [Câmera e Óptica: e.g., Hasselblad H6D-100c, 80mm f/2.8 lens, shallow depth of field] + [Paleta de Cores e Gradação Cinematográfica] + [Especificação de Detalhe: hyper-detailed, clean 8k render, no blur on subject, crisp reflections] --ar 16:9
```

**Instruções para o Usuário:**
1. Cole no seu Flow selecionando **Nano Banana Pro**.
2. Gere na proporção **16:9** (ou 21:9 se ultrawide).
3. Salve a imagem final como `hero-poster.webp` (ou `.png`) dentro de `projects/<nome-lp>/public/assets/`.

---

### B. Prompt para Veo 3 (Vídeo de Fundo / Motion Loop)
O Veo 3 entrega movimentação de câmera contínua e dinâmica física sem artefatos de morphing.

**Estrutura do Prompt:**
```text
Cinematic slow-motion shot of [descrição do sujeito/ambiente baseado na imagem do Nano Banana Pro]. Camera performs a slow, subtle forward dolly-in with a delicate 10-degree orbital pan around the center axis. Ambient microscopic dust motes floating gently in soft directional volumetric light beams. Smooth subtle surface reflections shifting as the camera moves. Fluid cinematic pacing, 24fps, film grain, steadycam stabilization, seamless continuous ambient motion, high dynamic range, photorealistic texture.
```

**Instruções para o Usuário:**
1. No seu Flow, use a imagem gerada no Nano Banana Pro como referência de início (se em modo Image-to-Video) ou rode o prompt acima diretamente no **Veo 3**.
2. Configure a duração para 4 a 6 segundos com movimento contínuo suave.
3. Salve o arquivo de vídeo como `hero-bg.mp4` dentro de `projects/<nome-lp>/public/assets/`.

---

## 3. Blueprint do Componente Hero (`CinematicHeroVideo.tsx`)

O vídeo de fundo não pode comprometer a pontuação de Core Web Vitals nem a acessibilidade. Use este padrão obrigatório:

```tsx
"use client";

import React, { useRef, useEffect, useState } from "react";

interface CinematicHeroProps {
  title: React.ReactNode;
  subtitle: string;
  ctaPrimary: { label: string; href: string };
  ctaSecondary?: { label: string; href: string };
  videoSrc: string;
  posterSrc: string;
}

export const CinematicHeroVideo: React.FC<CinematicHeroProps> = ({
  title,
  subtitle,
  ctaPrimary,
  ctaSecondary,
  videoSrc,
  posterSrc,
}) => {
  const videoRef = useRef<HTMLVideoElement>(null);
  const [isPlaying, setIsPlaying] = useState(true);

  // Auto-pause quando fora da tela para poupar GPU/Bateria
  useEffect(() => {
    const video = videoRef.current;
    if (!video) return;

    const observer = new IntersectionObserver(
      ([entry]) => {
        if (entry.isIntersecting) {
          video.play().catch(() => {});
          setIsPlaying(true);
        } else {
          video.pause();
          setIsPlaying(false);
        }
      },
      { threshold: 0.25 }
    );

    observer.observe(video);
    return () => observer.disconnect();
  }, []);

  return (
    <section className="relative min-h-[90vh] flex items-center justify-center overflow-hidden bg-zinc-950 px-6 py-24 sm:py-32">
      {/* Camada de Vídeo de Fundo */}
      <div className="absolute inset-0 z-0 pointer-events-none">
        <video
          ref={videoRef}
          src={videoSrc}
          poster={posterSrc}
          autoPlay
          muted
          loop
          playsInline
          className="w-full h-full object-cover object-center transition-opacity duration-1000"
        />
        {/* Máscara de Contraste e Legibilidade (WCAG AA Compliant) */}
        <div className="absolute inset-0 bg-gradient-to-t from-zinc-950 via-zinc-950/50 to-zinc-950/80" />
        <div className="absolute inset-0 bg-[radial-gradient(ellipse_at_center,_var(--tw-gradient-stops))] from-transparent via-zinc-950/40 to-zinc-950/90" />
      </div>

      {/* Conteúdo de Texto e Ações */}
      <div className="relative z-10 max-w-4xl mx-auto text-center flex flex-col items-center">
        <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full border border-white/10 bg-white/5 backdrop-blur-md mb-8 text-xs font-medium text-zinc-300 tracking-wide">
          <span className="w-2 h-2 rounded-full bg-emerald-400 animate-pulse" />
          Lançamento Oficial
        </div>

        <h1 className="text-4xl sm:text-6xl md:text-7xl font-semibold tracking-tighter text-zinc-100 leading-[1.08] max-w-3xl">
          {title}
        </h1>

        <p className="mt-6 text-base sm:text-lg md:text-xl text-zinc-400 font-normal leading-relaxed max-w-2xl text-balance">
          {subtitle}
        </p>

        <div className="mt-10 flex flex-col sm:flex-row items-center gap-4 w-full justify-center">
          <a
            href={ctaPrimary.href}
            className="w-full sm:w-auto inline-flex items-center justify-center px-8 py-3.5 rounded-xl bg-zinc-100 text-zinc-950 font-medium text-sm transition-all duration-200 hover:bg-white active:scale-[0.98] shadow-lg shadow-white/5"
          >
            {ctaPrimary.label}
          </a>
          {ctaSecondary && (
            <a
              href={ctaSecondary.href}
              className="w-full sm:w-auto inline-flex items-center justify-center px-8 py-3.5 rounded-xl bg-zinc-900/80 border border-zinc-800 text-zinc-200 font-medium text-sm transition-all duration-200 hover:bg-zinc-800 hover:text-white active:scale-[0.98] backdrop-blur-sm"
            >
              {ctaSecondary.label}
            </a>
          )}
        </div>
      </div>
    </section>
  );
};
```

---

## 4. Checklist Impeccable de Entrega (Audit P0 a P3)

Antes de considerar a LP pronta:
- **P0 (Crítico):** O vídeo possui `poster` para carregar imediatamente sem tela preta? Possui `muted`, `playsInline` e `loop`? O contraste do texto sobre o vídeo atinge WCAG AA?
- **P1 (Interatividade):** Todos os botões e links possuem feedback tátil (`active:scale-[0.98]` ou Framer Motion)?
- **P2 (Responsividade):** A tipografia ajusta proporcionalmente no mobile sem quebras desastrosas de linha?
- **P3 (Polimento):** As bordas possuem transparência calculada (`border-white/10`) e as sombras direcionais criam sensação de profundidade real?
