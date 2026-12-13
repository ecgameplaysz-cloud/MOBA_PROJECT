#!/usr/bin/env python3
"""Baixa os packs oficiais (CC0) do KayKit em commits fixos, copia só o que o jogo usa
e gera documentation/ASSET_INVENTORY.json. Uso: python3 tools/baixar_assets.py"""
import datetime, hashlib, json, os, shutil, subprocess, tempfile

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ORG = "https://github.com/KayKit-Game-Assets/"
PACKS = {
    "aventureiros": ("KayKit-Character-Pack-Adventures-1.0", "672074b73ba276876a19e8816ecdc5241817ab47", "addons/kaykit_character_pack_adventures"),
    "esqueletos": ("KayKit-Character-Pack-Skeletons-1.0", "15b62b9bad122f72926c10fb14d622c73819fa54", "addons/kaykit_character_pack_skeletons"),
    "medieval": ("KayKit-Medieval-Hexagon-Pack-1.0", "84fa4e91af6a88989be7c99e0891cede11f2ca38", "addons/kaykit_medieval_hexagon_pack"),
    "halloween": ("KayKit-Halloween-Bits-1.0", "6dc69bf6b2fa766a985754f35ec6a0324090e6c6", "addons/kaykit_halloween_bits"),
}
# pack: {pasta de destino: [(nome do arquivo, categoria)]}
USADOS = {
    "aventureiros": {"herois": [("Knight.glb", "heróis"), ("Mage.glb", "heróis"), ("Rogue_Hooded.glb", "heróis")],
                     "efeitos": [("arrow.gltf", "projéteis")]},
    "esqueletos": {"minions": [("Skeleton_Minion.glb", "monstros")], "monstros": [("Skeleton_Warrior.glb", "monstros")]},
    "medieval": {
        "cenario": [(n + ".gltf", c) for n, c in [
            ("building_castle_blue", "fortalezas"), ("building_castle_red", "fortalezas"),
            ("building_tower_A_blue", "torres"), ("building_tower_A_red", "torres"),
            ("rock_single_A", "rochas"), ("rock_single_C", "rochas"), ("rock_single_E", "rochas"),
            ("tree_single_A", "árvores"), ("tree_single_B", "árvores"),
            ("trees_A_medium", "árvores"), ("trees_B_medium", "árvores")]],
        "natureza": [(n + ".gltf", c) for n, c in [
            ("mountain_A_grass", "montanhas"), ("mountain_B_grass_trees", "montanhas"), ("mountain_C_grass_trees", "montanhas"),
            ("hills_A_trees", "montanhas"), ("hills_B_trees", "montanhas"), ("trees_A_small", "vegetação"), ("trees_B_small", "vegetação"),
            ("waterlily_A", "água"), ("waterplant_A", "água"), ("waterplant_B", "água"),
            ("flag_blue", "bases"), ("flag_red", "bases")]],
    },
    "halloween": {"natureza": [(n + ".gltf", "árvores") for n in
                  ["tree_dead_medium", "tree_dead_large", "tree_pine_orange_medium", "tree_pine_orange_large"]]},
}

def git(pasta, *args):
    subprocess.run(["git", "-C", pasta, *args], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

def sha(caminho):
    with open(caminho, "rb") as f:
        return hashlib.sha256(f.read()).hexdigest()

def achar(base, nome):
    achados = sorted(os.path.join(p, nome) for p, _, fs in os.walk(base) if nome in fs and "fbx" not in p)
    if not achados:
        raise SystemExit("não encontrado no pack: " + nome)
    return achados[0]

def main():
    inventario = []
    with tempfile.TemporaryDirectory() as tmp:
        for chave, (repo, commit, addon) in PACKS.items():
            pasta = os.path.join(tmp, chave)
            os.makedirs(pasta)
            git(pasta, "init", "-q")
            git(pasta, "fetch", "-q", "--depth", "1", ORG + repo, commit)
            git(pasta, "checkout", "-q", "FETCH_HEAD")
            licenca = open(os.path.join(pasta, "LICENSE.txt"), encoding="utf-8", errors="replace").read()
            if "CC0" not in licenca:
                raise SystemExit("licença inesperada em " + repo)
            destino_lic = os.path.join(RAIZ, "project/assets/licencas", repo + ".txt")
            os.makedirs(os.path.dirname(destino_lic), exist_ok=True)
            shutil.copyfile(os.path.join(pasta, "LICENSE.txt"), destino_lic)
            for destino, arquivos in USADOS[chave].items():
                pasta_destino = os.path.join(RAIZ, "project/assets", destino)
                os.makedirs(pasta_destino, exist_ok=True)
                for nome, categoria in arquivos:
                    origem = achar(os.path.join(pasta, addon), nome)
                    copiar = [origem]
                    if nome.endswith(".gltf"):
                        dados = json.load(open(origem))
                        for item in dados.get("buffers", []) + dados.get("images", []):
                            if "uri" in item:
                                copiar.append(os.path.join(os.path.dirname(origem), item["uri"]))
                    for c in copiar:
                        alvo = os.path.join(pasta_destino, os.path.basename(c))
                        # Arquivo já existente e diferente nunca é sobrescrito sem aviso.
                        if os.path.exists(alvo) and sha(alvo) != sha(c):
                            raise SystemExit("conflito: " + alvo)
                        shutil.copyfile(c, alvo)
                        rel = os.path.relpath(alvo, RAIZ)
                        if any(i["local"] == rel for i in inventario):
                            continue
                        inventario.append({
                            "nome": os.path.basename(c), "categoria": categoria, "autor": "Kay Lousberg",
                            "biblioteca": "KayKit (GitHub oficial)", "link_original": f"{ORG}{repo}/tree/{commit}",
                            "caminho_no_pack": os.path.relpath(c, pasta), "licenca": "CC0 1.0",
                            "link_licenca": "https://creativecommons.org/publicdomain/zero/1.0/",
                            "formato": os.path.splitext(c)[1][1:], "data_obtencao": datetime.date.today().isoformat(),
                            "local": rel, "bytes": os.path.getsize(alvo), "sha256": sha(alvo)})
    with open(os.path.join(RAIZ, "documentation/ASSET_INVENTORY.json"), "w", encoding="utf-8") as f:
        json.dump(sorted(inventario, key=lambda i: i["local"]), f, ensure_ascii=False, indent=1)
    print(len(inventario), "arquivos,", sum(i["bytes"] for i in inventario), "bytes")

if __name__ == "__main__":
    main()
