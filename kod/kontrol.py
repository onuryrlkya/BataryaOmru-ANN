"""Colab çıktılarından README'deki MAE değerlerini yeniden hesapla."""
from pathlib import Path
import numpy as np
import pandas as pd

base = Path(__file__).resolve().parents[1] / "sonuclar"
expected = [(154.36, 424.81), (111.76, 185.57), (110.79, 187.81), (116.34, 191.84)]
for version, target in enumerate(expected, 1):
    folder = base / f"v{version}"
    if version == 1:
        d = pd.read_csv(folder / "tahminler.csv").query("k == 50 and w == 1 and model == 'MLP'")
        d = d.rename(columns=dict(grup="group", hucre="cell", gercek="true", tahmin="predicted"))
    else:
        d = pd.read_csv(folder / "tahmin.csv")
        if version == 2:
            d = d[d.model == "Eğim"]
        if version == 3:
            d = d[d.model == "tanh 16"]
    assert not d.duplicated(["group", "cell", "seed"]).any()
    assert d.groupby("group").cell.nunique().tolist() == [43, 40]
    assert d.groupby(["group", "cell"]).size().eq(5).all()
    mae = (d.true - d.predicted).abs().groupby(d.group).mean()
    np.testing.assert_allclose(mae, target, atol=0.005, rtol=0)
    print(f"V{version}", mae.round(2).to_dict())

outer = pd.read_csv(base / "v4/dis_katlar.csv")
assert len(outer) == outer.cell.nunique() == 41
error = outer[["42", "123", "456", "789", "2026"]].sub(outer.true, axis=0).abs()
np.testing.assert_allclose(error.mean(axis=1), outer.MAE)
assert round(error.to_numpy().mean(), 2) == 184.14
print("V4 dış kat MAE", round(error.to_numpy().mean(), 2))
