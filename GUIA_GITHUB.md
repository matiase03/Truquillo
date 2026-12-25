# Cómo compilar Truco: Sin Patrón (Godot 4) desde el celu

## Paso 1 (una sola vez): Crear el secret `GH_PAT`
1. En GitHub: **Settings → Developer settings → Personal access tokens → Tokens (classic) → Generate new token**.
2. Marcá los casilleros **`repo`** y **`workflow`**.
3. Copiá el token y en tu repositorio andá a **Settings → Secrets and variables → Actions → New repository secret**:
   - Name: `GH_PAT`
   - Secret: pegás el token.

## Paso 2 (una sola vez): Pegar `descomprimir.yml`
Creá el archivo `.github/workflows/descomprimir.yml` en tu repo y pegá el contenido del archivo que viene acá adentro.

## Paso 3 (cada vez que te paso un nuevo `.zip`):
1. Renombrá el zip que te doy a **`update.zip`**.
2. Subilo a la raíz del repo desde el celu.
3. **GitHub Actions** lo descomprime solo en la raíz (incluidos los `.github/workflows/`), borra el `update.zip`, guarda todo y dispara **`Compilar APK Godot 4`**.
4. Cuando termine la corrida, bajás **`Truco-Sin-Patron-Godot-APK`** y lo instalás en tu Moto G72.
