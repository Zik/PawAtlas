"""Pack the settings menu artwork into a Retail TGA texture (Pillow)."""

from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
TILE = 64


def main():
    atlas = Image.new("RGBA", (4 * TILE, 4 * TILE))
    with Image.open(ROOT / "tools/art/SettingsNavigation.png") as sheet:
        width, height = sheet.size
        for index in range(9):
            column, row = index % 3, index // 3
            icon = sheet.crop((column * width // 3, row * height // 3,
                               (column + 1) * width // 3, (row + 1) * height // 3))
            bounds = icon.getchannel("A").point(lambda a: 255 if a >= 48 else 0).getbbox()
            if not bounds:
                raise ValueError(f"Empty icon at row {row + 1}, column {column + 1}")
            icon = icon.crop(bounds)
            icon.thumbnail((TILE - 4, TILE - 4), Image.Resampling.LANCZOS)
            atlas.paste(icon, (index % 4 * TILE + (TILE - icon.width) // 2,
                               index // 4 * TILE + (TILE - icon.height) // 2))
    atlas.save(ROOT / "Media/Controls/SettingsNavigation.tga", orientation=1)


if __name__ == "__main__":
    main()
