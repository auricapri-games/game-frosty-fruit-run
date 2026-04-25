# Frosty Fruit Run — sprite brief

**Strategy**: generated
**Palette**: oceano_profundo

## Sprites required

- sorvete.png 50x60 sorvete personagem colorido com olhos
- fruta_apple.png 30x30 vermelha
- fruta_banana.png 30x30 amarela
- fruta_grape.png 30x30 roxo
- inimigo_blob.png 40x40 monstro azul
- ice_block.png 60x60 bloco gelo translucido
- tile_floor.png 60x60 tile chao
- tile_wall.png 60x60 wall pedra

## How to generate

1. Implement `scripts/gen_sprites.py` to draw each sprite via PIL.
2. Use AppColors.primary / secondary / accent / background / text — derive
   the actual hex by reading `lib/ds/app_colors.dart` (already generated
   from palette `oceano_profundo`).
3. Output PNGs to `assets/sprites/` matching the names above.
4. Run `python3 scripts/gen_sprites.py` from the repo root.

## Composition rules

- Every sprite must be ON-THEME (`oceano_profundo`). No alien colors.
- Use gradients + soft shadows where appropriate (not flat fill).
- Transparent background (RGBA) on every PNG.
- Anti-aliased edges (PIL's `draw.ellipse` etc handle this).
- Keep filesizes small (each sprite < 30KB).
