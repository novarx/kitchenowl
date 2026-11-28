import re
from pathlib import Path

from flask import Blueprint, jsonify, send_file

from app.config import ITEM_ICON_DIR
from app.errors import NotFoundRequest

item_icons = Blueprint("item_icons", __name__)
# The "custom:" prefix and slug together must fit Item.icon (128 characters).
SLUG = re.compile(r"[a-z0-9][a-z0-9_-]{0,120}")
PNG_SIGNATURE = b"\x89PNG\r\n\x1a\n"


def is_pack_icon(path: Path) -> bool:
    if path.suffix != ".png" or not SLUG.fullmatch(path.stem):
        return False
    if not path.is_file(follow_symlinks=False):
        return False
    try:
        with path.open("rb") as image:
            return image.read(len(PNG_SIGNATURE)) == PNG_SIGNATURE
    except (FileNotFoundError, PermissionError):
        return False


@item_icons.get("")
def list_item_icons():
    """List the PNG icon names published by this instance's administrator."""
    if not ITEM_ICON_DIR:
        return jsonify([])
    directory = Path(ITEM_ICON_DIR)
    return jsonify(
        sorted(path.stem for path in directory.glob("*.png") if is_pack_icon(path))
    )


@item_icons.get("/<slug>.png")
def get_item_icon(slug: str):
    if not ITEM_ICON_DIR or not SLUG.fullmatch(slug):
        raise NotFoundRequest()
    path = Path(ITEM_ICON_DIR).absolute() / f"{slug}.png"
    if not is_pack_icon(path):
        raise NotFoundRequest()
    response = send_file(path, mimetype="image/png")
    response.headers["X-Content-Type-Options"] = "nosniff"
    return response
