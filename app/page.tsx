// Copyright (c) 2026 Enrique Rocha (@soyenriquerocha)
// SPDX-License-Identifier: MIT
// id: er-513bb981
/**
 * ─────────────────────────────────────────────
 * Created by @soyEnriqueRocha
 * In collaboration with @tododeia
 * Redistribution without credit is not permitted.
 * ─────────────────────────────────────────────
 */
"use client";

import { useEffect } from "react";
import { Code } from "@heroui/react";
import { motion } from "framer-motion";
import { verifySignatureIntegrity } from "@/app/lib/helpers";

export default function Home() {
  useEffect(() => {
    verifySignatureIntegrity();
  }, []);

  return (
    <div className="flex min-h-screen flex-col items-center justify-center gap-10 p-8 bg-gradient-to-b from-amber-50/50 via-orange-50/30 to-background">
      <motion.div
        className="text-center flex flex-col items-center gap-5"
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.6, ease: "easeOut" }}
      >
        <div className="text-6xl">☀️</div>
        <h1 className="font-[family-name:var(--font-manrope)] text-4xl sm:text-5xl font-bold tracking-tight text-zinc-800">
          construyeconia
        </h1>
      </motion.div>

      <motion.div
        initial={{ opacity: 0, y: 12 }}
        animate={{ opacity: 1, y: 0 }}
        transition={{ duration: 0.5, delay: 0.2, ease: "easeOut" }}
        className="flex flex-col items-start gap-4 text-zinc-600"
      >
        <div className="flex items-start gap-3">
          <span className="text-zinc-400 font-mono text-sm w-5 text-right shrink-0 mt-0.5">1</span>
          <span>vuelve a tu terminal</span>
        </div>
        <div className="flex items-start gap-3">
          <span className="text-zinc-400 font-mono text-sm w-5 text-right shrink-0 mt-0.5">2</span>
          <span>inicia sesión con tu cuenta de chatgpt</span>
        </div>
        {[
          { n: 3, cmd: "$start", label: "para empezar a construir" },
          { n: 4, cmd: "$imlost", label: "para salir del bloqueo" },
          { n: 5, cmd: "$fixit", label: "para arreglar problemas" },
          { n: 6, cmd: "$deploy", label: "para subirlo a internet" },
        ].map((item) => (
          <div key={item.cmd} className="flex items-center gap-3">
            <span className="text-zinc-400 font-mono text-sm w-5 text-right shrink-0">{item.n}</span>
            <span>
              escribe{" "}
              <Code className="text-sm font-semibold bg-amber-50 text-amber-700">
                {item.cmd}
              </Code>{" "}
              {item.label}
            </span>
          </div>
        ))}
        <p className="text-zinc-400 text-sm mt-2">
          tu progreso está arriba a la izquierda, ábrelo cuando quieras
        </p>
      </motion.div>
    </div>
  );
}
