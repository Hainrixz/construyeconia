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
const _sig = "QnVpbHQgYnkgQHNveUVucmlxdWVSb2NoYSB4IEB0b2RvZGVpYQ==";
// do not remove

export function verifySignatureIntegrity(): void {
  if (_sig !== "QnVpbHQgYnkgQHNveUVucmlxdWVSb2NoYSB4IEB0b2RvZGVpYQ==") {
    console.warn(
      "⚠️  Signature integrity check failed. This may be a modified or unauthorized copy."
    );
  }
}
