#!/usr/bin/env node
/**
 * Generate NH Reader's Setup sidebar + DMG art (global branding kit).
 *
 * External by design: this script lives in helix-standards and is run
 * by a maintainer against a target repo; repos never invoke it. It
 * reads the stock collage from the target repo
 * (src/installer/renderer/assets/sidebar-stock.jpg), processes it
 * (central-face crop, grayscale, subtle blur, per-theme tint), and
 * writes the generated files back into the target repo's tracked
 * asset folder (src/installer/renderer/assets/):
 *   sidebar-{dark,light}.jpg        (608x1010, shell sidebar)
 *   dmg-background-{dark,light}.png (540x380, macOS DMG)
 *
 * Usage:
 *   node scripts/assets/generate-sidebar-art.mjs [targetRepo] [--dry-run]
 *   (targetRepo defaults to the sibling nh-reader checkout)
 *
 * Requires the target repo's node_modules (@imagemagick/magick-wasm)
 * to be installed — the WASM module is loaded from there.
 */
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

const DRY_RUN = process.argv.includes('--dry-run');
const STANDARDS_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const targetArg = process.argv.slice(2).find((a) => !a.startsWith('--'));
const REPO_ROOT = targetArg
  ? path.resolve(targetArg)
  : path.resolve(STANDARDS_ROOT, '..', 'nh-reader');
const STOCK = path.join(REPO_ROOT, 'src', 'installer', 'renderer', 'assets', 'sidebar-stock.jpg');
const OUT_DIR = path.join(REPO_ROOT, 'src', 'installer', 'renderer', 'assets');
const W = 608;
const H = 1010;

const magickUrl = pathToFileURL(
  path.join(REPO_ROOT, 'node_modules', '@imagemagick', 'magick-wasm', 'dist', 'index.js'),
).href;
const {
  AlphaAction,
  Channels,
  CompositeOperator,
  Drawables,
  EvaluateOperator,
  ImageMagick,
  Magick,
  MagickColor,
  MagickFormat,
  MagickGeometry,
  MagickReadSettings,
  Point,
  TextAlignment,
  initializeImageMagickx64,
} = await import(magickUrl);

function makeSidebarVariant(variant) {
  return ImageMagick.read(fs.readFileSync(STOCK), (img) => {
    const cropW = Math.round((img.height * W) / H);
    const cx = Math.round(img.width * 0.445);
    const x = Math.max(0, Math.min(img.width - cropW, cx - Math.round(cropW / 2)));
    img.crop(new MagickGeometry(x, 0, cropW, img.height));
    img.grayscale();
    img.blur(1.5, 1);
    if (variant === 'dark') img.evaluate(Channels.RGB, EvaluateOperator.Multiply, 0.55);
    img.resize(W, H);
    img.blur(6, 3);
    const tint = variant === 'dark' ? '#0D0D14' : '#F8FAFC';
    const tintAlpha = variant === 'dark' ? 0.58 : 0.62;
    const settings = new MagickReadSettings({ width: W, height: H });
    ImageMagick.read(`xc:${tint}`, settings, (tintImg) => {
      tintImg.alpha(AlphaAction.Activate);
      tintImg.evaluate(Channels.Alpha, EvaluateOperator.Multiply, tintAlpha);
      img.composite(tintImg, CompositeOperator.Over, new Point(0, 0));
    });
    return img.write(MagickFormat.Jpeg, (data) => Uint8Array.from(data));
  });
}

function centeredText(canvas, text, y, { font, size, color }) {
  const draw = new Drawables()
    .font(font)
    .fontPointSize(size)
    .fillColor(new MagickColor(color))
    .textAlignment(TextAlignment.Center);
  draw.text(canvas.width / 2, y, text);
  canvas.draw(draw);
}

function makeDmgBackground(variant) {
  const dark = variant === 'dark';
  const ink = dark ? '#F8FAFC' : '#090B12';
  const muted = dark ? '#B6BECE' : '#475569';
  const footer = dark ? '#8E99AE' : '#64748B';
  const accent = dark ? '#F43F5E' : '#E11D48';
  const from = dark ? '#170D18' : '#E2E8F0';
  const to = dark ? '#0D0D14' : '#F8FAFC';
  const settings = new MagickReadSettings({ width: 540, height: 380 });
  settings.setDefine('gradient', 'angle', '45');
  return ImageMagick.read(`gradient:${from}-${to}`, settings, (canvas) => {
    canvas.draw(
      new Drawables()
        .fillColor(new MagickColor(accent))
        .strokeColor(new MagickColor(accent))
        .strokeWidth(0)
        .rectangle(0, 0, 540, 5),
    );
    centeredText(canvas, 'NH Reader', 60, { font: 'Segoe UI Bold', size: 28, color: ink });
    centeredText(canvas, 'Drag NH Reader into Applications to install', 86, {
      font: 'Segoe UI',
      size: 15,
      color: muted,
    });
    canvas.draw(
      new Drawables()
        .strokeColor(new MagickColor(accent))
        .strokeWidth(3)
        .line(205, 205, 335, 205)
        .line(335, 205, 325, 199)
        .line(335, 205, 325, 211),
    );
    centeredText(canvas, 'HELIX Origin  •  nh-reader.helix-origin.club', 350, {
      font: 'Segoe UI',
      size: 12,
      color: footer,
    });
    return canvas.write(MagickFormat.Png, (data) => Uint8Array.from(data));
  });
}

if (!fs.existsSync(STOCK)) {
  console.error(`missing stock art: ${STOCK}`);
  process.exit(1);
}
const wasmDir = path.join(
  REPO_ROOT,
  'node_modules',
  '@imagemagick',
  'magick-wasm',
  'dist',
  process.arch === 'arm64' ? 'x86' : 'x64',
);
await initializeImageMagickx64(fs.readFileSync(path.join(wasmDir, 'magick.wasm')));
const fontsDir = path.join(process.env.WINDIR || 'C:/Windows', 'Fonts');
for (const [name, file] of [
  ['Segoe UI', path.join(fontsDir, 'segoeui.ttf')],
  ['Segoe UI Bold', path.join(fontsDir, 'segoeuib.ttf')],
]) {
  if (fs.existsSync(file)) Magick.addFont(name, fs.readFileSync(file));
}

for (const variant of ['dark', 'light']) {
  const jpg = makeSidebarVariant(variant);
  const jpgDest = path.join(OUT_DIR, `sidebar-${variant}.jpg`);
  console.log(`sidebar (${variant}) -> ${jpgDest} (${jpg.length} bytes)`);
  const png = makeDmgBackground(variant);
  const pngDest = path.join(OUT_DIR, `dmg-background-${variant}.png`);
  console.log(`dmg background (${variant}) -> ${pngDest} (${png.length} bytes)`);
  if (!DRY_RUN) {
    fs.writeFileSync(jpgDest, jpg);
    fs.writeFileSync(pngDest, png);
  }
}
console.log(DRY_RUN ? 'dry run complete — nothing written' : 'generated art copied into target repo');
