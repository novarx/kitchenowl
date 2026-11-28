import pytest
from app.controller import item_icons_controller
from PIL import Image


@pytest.fixture
def icon_dir(tmp_path, monkeypatch):
    directory = tmp_path / "icons"
    directory.mkdir()
    monkeypatch.setattr(item_icons_controller, "ITEM_ICON_DIR", str(directory))
    return directory


def test_disabled_pack(client, monkeypatch):
    monkeypatch.setattr(item_icons_controller, "ITEM_ICON_DIR", None)
    assert client.get("/api/item-icons").get_json() == []
    assert client.get("/api/item-icons/coffee.png").status_code == 404


def test_pack_list_and_image(client, icon_dir):
    Image.new("RGB", (2, 2), color="green").save(icon_dir / "tea.png")
    png = (icon_dir / "tea.png").read_bytes()
    (icon_dir / "coffee-dark.png").write_bytes(png)
    (icon_dir / "invalid.png").write_text("Not an image")
    (icon_dir / "invalid slug.png").write_bytes(png)
    (icon_dir / "subfolder.png").mkdir()
    outside = icon_dir.parent / "outside.png"
    outside.write_bytes(png)
    (icon_dir / "linked.png").symlink_to(outside)

    assert client.get("/api/item-icons").get_json() == ["coffee-dark", "tea"]
    response = client.get("/api/item-icons/coffee-dark.png")
    assert response.status_code == 200
    assert response.mimetype == "image/png"
    assert response.data == png
    assert response.headers["X-Content-Type-Options"] == "nosniff"
    cached = client.get(
        "/api/item-icons/coffee-dark.png",
        headers={"If-None-Match": response.headers["ETag"]},
    )
    assert cached.status_code == 304
    for name in ("linked", "invalid", "missing", "invalid%20slug", "../outside"):
        assert client.get(f"/api/item-icons/{name}.png").status_code == 404
