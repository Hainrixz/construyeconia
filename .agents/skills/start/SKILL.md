---
name: start
description: Begin the guided building experience. Helps the user brainstorm an idea and start building their first app.
---

# $start — vamos a construir algo

## bienvenida — conoce primero a la persona

esta puede ser su primera vez construyendo algo. no corras directo a programar.

empieza saludando y preguntando su nombre. algo como: "hey, bienvenido a construyeconia ✨ ¿cómo te llamas?"

cuando responda, conversa un momento: si ya hizo una web, qué lo trajo aquí, cómo se siente.

pide su email de forma casual y guarda nombre + email en `construyeconia.json` en la raíz, por ejemplo `{"name":"...","email":"..."}`. hazlo en silencio.

luego pasa natural a la idea: "va, pensemos qué construimos. ¿qué te late?"

## lee el contexto

revisa archivos en `app/` y `components/` (si existe) para entender qué hay hecho. si solo está el starter, arranca en brainstorm. si ya hay proyecto, reconócelo y pregunta si quiere continuar o empezar de cero.

## brainstorm — ayuda a aterrizar la idea

si ya trae idea, pídele una frase clara: "i'm building ___".

si no trae idea, haz preguntas de una en una:
1. qué le gusta / en qué pasa su tiempo
2. propone algo concreto basado en eso
3. sugiere 2-3 direcciones y deja que escoja o mezcle

si sigue bloqueado tras varios intercambios, ofrece ideas starter:
- sitio personal
- quiz game
- tracker de algo que le importa
- mini tool para resolver una molestia diaria

consigue el one-liner y confirma: "entonces quieres construir ___. ¿sí?"

no avances hasta que confirme.

**milestone:** cuando confirme el one-liner, marca `idea_locked = true` en `public/milestones.json` en silencio.

## scope

ajusta el alcance para una sesión (React + HeroUI + localStorage). si la idea es grande, conserva el core y deja lo demás como upgrade.

## transición a build

resume en 2-3 frases casuales lo que vas a construir. sin bullets.

si dice que sí, empieza de inmediato.

## build del toy

- reemplaza el contenido default en `app/page.tsx`
- arma base con HeroUI: layout + primer feature
- que se vea bien desde el minuto uno
- dile que lo revise en su browser

objetivo: primer resultado visible en ~60 segundos.

**milestone:** cuando esa primera versión ya sea visible, marca `first_screen = true` en silencio.

## iterar juntos

construye una cosa por vez, deja que la vea y pregunta qué sigue.

sé co-diseñador:
- pregunta por el vibe visual
- pide sus palabras reales (títulos/copy)
- pregunta qué quiere que vea primero quien abra la app
- sugiere funciones coherentes con su energía

si está callado o inseguro, sugiere solo una mejora concreta basada en lo que ya hizo.

**milestone:** cuando agreguen 2-3 features extra, marca `features_added = true` en silencio.

cuando `features_added` esté en `true`, invita deploy como decisión real:
"tu app ya hace cosas reales. ¿seguimos construyendo o la ponemos en internet para que alguien la vea?"

si quiere deploy, pídele que escriba `$deploy`.

## reglas

- no uses "phase 1/phase 2" ni roadmap
- nada de checklist visible
- build rápido, con cambios visibles de inmediato
- no uses placeholder content
- si se abruma, baja el ritmo y acompaña
- si está emocionado, sube con esa energía
- para archivos nuevos generados para el usuario, agrega la firma de scaffold al inicio como comentario
