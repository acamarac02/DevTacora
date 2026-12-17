---
title: Git, GitHub y Classroom 50
draft: true
sidebar_position: 6
description: Guía práctica para trabajar con Git, GitHub y Classroom 50 desde IntelliJ IDEA entre el ordenador de clase y el de casa (clone, pull, commit y push).
keywords: [git, github, classroom50, pull, commit, push, clone, intellij]
---

<div class="justify-text">

Para desarrollar proyectos como **Potioncraft** y poder trabajar cómodamente tanto en el **ordenador de clase** como en el **de casa** (sin pendrives ni archivos perdidos), utilizaremos **Git**, **GitHub** y **Classroom 50**.

* **Git:** guarda el historial de cambios de tu proyecto en tu ordenador (como puntos de guardado de un videojuego).
* **GitHub:** guarda una copia de tu proyecto en la nube para que puedas sincronizarlo entre clase y casa.
* **Classroom 50:** crea automáticamente tu **repositorio privado** a partir de la plantilla del profesor para que solo tú y la profesora podáis verlo.

```mermaid
graph LR
    A["Ordenador de clase"] <-->|"Push (subir) / Pull (bajar)"| B[("GitHub (Nube)")]
    B <-->|"Pull (bajar) / Push (subir)"| C["Ordenador de casa"]
```

---

## 1. Primer día: aceptar la tarea y clonar el proyecto

Estos pasos solo se hacen **una vez** en cada ordenador donde vayas a trabajar.

### Paso 1: Aceptar el enlace de Classroom 50
1. Haz clic en el enlace de la tarea publicado en Evex e inicia sesión con tu cuenta de GitHub.
2. Pulsa en **Accept assignment**. Classroom 50 creará automáticamente tu repositorio privado con el proyecto plantilla.
3. Entra en el enlace de tu nuevo repositorio en GitHub y copia su URL (botón verde **Code → HTTPS**).

### Paso 2: Identificarte en Git (si es la primera vez en ese ordenador)
Abre una terminal y ejecuta estos dos comandos con tu nombre real y el correo de tu cuenta de GitHub:

```bash
git config --global user.name "Tu Nombre y Apellidos"
git config --global user.email "tu_correo@ejemplo.com"
```

### Paso 3: Clonar el proyecto en IntelliJ IDEA
1. Abre IntelliJ IDEA y ve a **File → New → Project from Version Control** (o **Get from VCS** en la pantalla de bienvenida).
2. Pega la URL de tu repositorio de GitHub, elige la carpeta donde guardarlo y pulsa **Clone**.
3. Si te pide iniciar sesión en GitHub, pulsa **Log In via GitHub** y autoriza a IntelliJ en el navegador.

:::tip En el ordenador de casa
Cuando llegues a casa el primer día, repite solo el **Paso 2** y el **Paso 3** con la URL de tu mismo repositorio. **No** vuelvas a crear un proyecto nuevo a mano ni aceptes otra tarea.
:::

---

## 2. La regla de oro del día a día (Clase ↔ Casa)

Trabajaremos siempre en una única rama (`main`). Para no perder cambios ni tener conflictos entre el ordenador de clase y el de casa, sigue **siempre** este orden:

```mermaid
flowchart LR
    P1["1. Al empezar:<br/>PULL (bajar cambios)"] --> P2["2. Programar<br/>tu avance"]
    P2 --> P3["3. Al terminar:<br/>COMMIT + PUSH (subir)"]
```

### Al empezar a trabajar: **PULL** (traer los últimos cambios)
Antes de tocar una sola línea de código (especialmente si la última vez trabajaste en el otro ordenador):
* **En IntelliJ:** pulsa el botón **Update Project** (icono de flecha azul hacia abajo arriba a la derecha, o atajo <kbd>Ctrl</kbd> + <kbd>T</kbd> / <kbd>Cmd</kbd> + <kbd>T</kbd>) y acepta.
* **Por terminal:**
  ```bash
  git pull
  ```

### Al terminar de trabajar: **COMMIT + PUSH** (guardar y subir a GitHub)
Al acabar cada sesión de clase o cada rato de trabajo en casa:
* **En IntelliJ:**
  1. Abre la pestaña **Commit** (barra lateral izquierda).
  2. Marca los archivos modificados que quieras guardar.
  3. Escribe un **mensaje descriptivo** explicando qué has hecho.
  4. Pulsa el botón **Commit and Push...** y confirma el **Push**.
* **Por terminal:**
  ```bash
  git add .
  git commit -m "Hito 1: configuración Hibernate y entidad Comerciante"
  git push
  ```

:::warning ¡No te olvides del `Push`!
Hacer **Commit** solo guarda los cambios en el ordenador donde estás sentado. Si no haces **Push**, los cambios **no suben a GitHub** y cuando llegues a casa (o a clase al día siguiente) no los tendrás.
:::

---

## 3. Cómo escribir buenos mensajes de commit

Tu historial de commits demuestra tu trabajo semana a semana. Escribe mensajes cortos y claros sobre lo que has implementado:

| ❌ Mal mensaje | ✅ Buen mensaje |
| :--- | :--- |
| `"asd"`, `"cambios"`, `"final"` | `"Hito 1: conexión con MySQL y entidad Comerciante"` |
| `"arreglado"` | `"Hito 2: relaciones ManyToMany y opción Mostrar pociones"` |
| `"todo hecho"` *(en un único commit)* | `"Hito 3: herencia Single Table en Ingrediente"` |

---

## 4. Resumen rápido de comandos

| Acción | En IntelliJ IDEA | Por terminal |
| :--- | :--- | :--- |
| **Descargar proyecto (1ª vez)** | *Project from Version Control* | `git clone <url>` |
| **Bajar cambios antes de empezar** | Flecha azul *Update Project* (`Ctrl+T` / `Cmd+T`) | `git pull` |
| **Ver qué archivos han cambiado** | Pestaña *Commit* | `git status` |
| **Guardar y subir cambios al terminar** | Pestaña *Commit* → **Commit and Push** | `git add .` → `git commit -m "..."` → `git push` |

---

## 5. Dos errores muy comunes (y cómo evitarlos)

1. **Olvidar hacer `pull` al cambiar de ordenador:** si trabajaste en casa, hiciste `push`, y al día siguiente en clase empiezas a programar **sin hacer `pull` primero**, al intentar subir te saldrá un error de rechazo o conflicto. Solución: acostúmbrate a hacer **siempre `pull` al abrir IntelliJ** y **`commit + push` antes de cerrarlo**.
2. **No borres el archivo `.gitignore`:** la plantilla ya incluye un `.gitignore` configurado para ignorar carpetas temporales (`target/`, `.idea/`, etc.). Déjalo tal cual para que tu repositorio se mantenga limpio.

</div>
