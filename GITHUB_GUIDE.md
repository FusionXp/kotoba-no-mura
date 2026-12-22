# Cómo subir Kotoba no Mura a GitHub

Guía paso a paso para publicar el juego en `github.com/FusionXp/kotoba-no-mura` y activar su página web.

## 1. Crear el repositorio

1. Entra a https://github.com/new
2. **Repository name:** `kotoba-no-mura`
3. **Description:** `Pixel-art life game for learning Japanese from zero (Godot 4) · Work in progress`
4. Déjalo en **Public** y **no** marques README, .gitignore ni licencia (ya están en la carpeta).
5. Pulsa **Create repository**.

## 2. Subir la carpeta

### Opción A: GitHub Desktop (la más fácil)

1. Abre GitHub Desktop → **File → Add local repository…**
2. Elige `C:\Users\Joel\Documents\kotoba-no-mura`.
3. Te dirá que no es un repositorio: pulsa **create a repository** y luego **Create repository**.
4. Abajo a la izquierda escribe el mensaje `First public version (v0.1, work in progress)` y pulsa **Commit to main**.
5. Pulsa **Publish repository**, quita la marca de **Keep this code private** y publica.

### Opción B: con comandos (Git Bash o terminal en la carpeta)

```bash
git init
git add .
git commit -m "First public version (v0.1, work in progress)"
git branch -M main
git remote add origin https://github.com/FusionXp/kotoba-no-mura.git
git push -u origin main
```

## 3. Activar la página web

1. En el repositorio entra a **Settings → Pages**.
2. En **Source** elige **Deploy from a branch**.
3. En **Branch** elige `main` y la carpeta `/docs`, y pulsa **Save**.
4. Espera 1 o 2 minutos. La página queda en https://fusionxp.github.io/kotoba-no-mura/

## 4. Poner la versión para jugar en el navegador (cuando quieras)

1. En Godot: **Proyecto → Exportar…**
2. Si te pide plantillas, pulsa **Administrar plantillas de exportación → Descargar e instalar**.
3. Elige el preset **Web** y pulsa **Exportar proyecto**. Ya está configurado para guardar en `docs/jugar/`.
4. Haz commit y push. El botón «Jugar en el navegador» de la página abrirá el juego.

## 5. Detalles que hacen ver el repo profesional

- En la página del repo, junto a **About**, pulsa el engranaje y pon:
  - **Website:** `https://fusionxp.github.io/kotoba-no-mura/`
  - **Topics:** `godot`, `godot4`, `pixel-art`, `japanese`, `language-learning`, `indie-game`, `gdscript`
- En **Settings → General → Social preview** sube `docs/share.png`.
- Cuando hagas un avance grande, crea un **Release** (por ejemplo `v0.1`) en la sección **Releases**.
