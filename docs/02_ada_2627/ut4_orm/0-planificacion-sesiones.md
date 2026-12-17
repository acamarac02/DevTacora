---
title: Planificación docente y sesiones
draft: true
sidebar_position: 0
description: Planificación docente y correspondencia entre sesiones de aula y ficheros de contenido para la UT4 (ORM con JPA, Hibernate y JPQL).
keywords: [planificacion, sesiones, ut4, ada, orm, jpa, hibernate, jpql, draft]
---

<div class="justify-text">

## Planificación de sesiones - UT4: Herramientas de mapeo objeto-relacional (ORM)

Documento interno de organización docente. Este archivo está configurado como `draft: true`, por lo que solo es visible en el entorno de desarrollo local (`localhost`) y no se compilará en la versión final de producción.

**Enfoque pedagógico para este grupo:**
* **Nivel práctico y directo:** evitar teoría interna profunda de Hibernate (cachés de 2º nivel, proxies complejos, patrones avanzados de transacciones) y centrarnos en lo estrictamente necesario para trabajar con solvencia con JPA/Hibernate y superar el proyecto **Potioncraft**.
* **Sin repetir UT3:** se dan por sabidos Maven (`pom.xml`), MySQL en Docker, el patrón Singleton, el concepto de CRUD, la composición de objetos y la idea de herencia *Single Table*.
* **Arquitectura constante:** mantener en todo el tema la estructura `Main` (menú/consola) → **Clase con lógica de negocio** → **Repositorio/s** (acceso a datos).

---

### Correspondencia entre sesiones y contenidos

| Sesión | Ficheros / Bloque | Tipo de sesión | Contenidos clave y objetivo práctico |
| :---: | :--- | :---: | :--- |
| **Sesión 1** | • `1-introduccion-orm-jpa-hibernate.md`<br/>• `2-entidades-y-crud-basico.md` | **Teoría + Demo guiada** | **Arranque con Hibernate, arquitectura en 3 capas y CRUD básico:**<br/>- Qué es un ORM (JPA vs. Hibernate) y por qué nos ahorra el trabajo repetitivo de JDBC.<br/>- Dependencias Maven y plantilla de `persistence.xml` (`hbm2ddl.auto = none` para no alterar scripts SQL dados).<br/>- Reutilizar el Singleton de UT3: `JPAUtil` (`getInstancia()` + `getEntityManager()`).<br/>- Mapeo básico de entidades (`@Entity`, `@Table`, `@Id`, `@GeneratedValue(IDENTITY)`, `@Column`, `@Enumerated(EnumType.STRING)` y constructor vacío).<br/>- Arquitectura limpia desde el primer ejemplo: **`Main` → `Juego` (lógica de negocio) → `ArmaRepository` (acceso a datos)** con CRUD completo y plantilla fija de transacción. |
| **Sesión 2** | • `3-relaciones-jpa.md` | **Teoría + Demo guiada** | **Relaciones entre entidades:**<br/>- Mapeo de relaciones `@ManyToOne`, `@OneToOne`, `@OneToMany` y `@ManyToMany` (`@JoinColumn` y `@JoinTable`).<br/>- Regla práctica de **unidireccional vs. bidireccional** (`mappedBy` solo cuando realmente haya que navegar en ambos sentidos).<br/>- Carga `LAZY` vs. `EAGER`: qué es la `LazyInitializationException` y cómo resolverla de forma sencilla con `fetch = FetchType.EAGER`.<br/>- Cuidado con `toString()` en relaciones bidireccionales. |
| **Sesión 3** | • `4-herencia-y-ciclo-de-vida.md` | **Teoría + Taller práctico** | **Herencia *Single Table* y manejo práctico de estados:**<br/>- Trasladar la herencia de UT3 a JPA con `@Inheritance(SINGLE_TABLE)`, `@DiscriminatorColumn` y `@DiscriminatorValue`.<br/>- Mención breve (solo tabla resumen) de `JOINED` y `TABLE_PER_CLASS`.<br/>- Nociones prácticas del ciclo de vida: diferencia real entre `persist` y `merge`, modificación de entidades y cómo evitar errores al hacer `remove`. |
| **Sesión 4** | • `5-consultas-jpql.md` | **Teoría + Taller integrador** | **Consultas con JPQL:**<br/>- Sintaxis básica orientada a objetos (clases y atributos, no tablas ni columnas), `TypedQuery<T>` y parámetros `:nombre`.<br/>- Consultas con navegación por relaciones y mención breve de `JOIN FETCH`.<br/>- Conteo (`COUNT`), límite de resultados (`setMaxResults`) y borrado masivo (`DELETE FROM ...` con `executeUpdate()`).<br/>- Integración en la arquitectura `Main` → `Juego` → `Repositorios` como plantilla directa para **Potioncraft**. |

---

### Resumen de la estructura de ficheros de la UT

```text
docs/02_ada_2627/ut4_orm/
├── _category_.json                        # Configuración de categoría Docusaurus
├── 0-planificacion-sesiones.md            # (Este documento - draft: true)
├── 1-introduccion-orm-jpa-hibernate.md    # Sesión 1: Qué es ORM/JPA/Hibernate, Maven, persistence.xml y JPAUtil
├── 2-entidades-y-crud-basico.md           # Sesión 1: Anotaciones básicas, arquitectura en 3 capas y CRUD con EntityManager
├── 3-relaciones-jpa.md                    # Sesión 2: Relaciones 1:1, 1:N, N:M y carga LAZY/EAGER
├── 4-herencia-y-ciclo-de-vida.md          # Sesión 3: Herencia Single Table y uso práctico de persist/merge/remove
├── 5-consultas-jpql.md                    # Sesión 4: Consultas JPQL, filtros por relación, COUNT y DELETE masivo
└── 6-git-github-classroom50.md            # Guía práctica de Git, GitHub y Classroom 50 (clase ↔ casa)
```

</div>
