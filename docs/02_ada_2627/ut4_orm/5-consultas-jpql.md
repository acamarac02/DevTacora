---
title: Consultas con JPQL
draft: true
sidebar_position: 5
description: "Lenguaje de consultas JPQL orientado a objetos sobre la base de datos rpg: TypedQuery, parámetros nombrados, navegación por relaciones, JOIN FETCH, conteo y borrado masivo."
keywords: [jpql, typedquery, join fetch, count, delete, executeupdate, jpa, hibernate]
---

<div class="justify-text">

Hasta ahora solo hemos usado `em.find()` (buscar por `id`) y `SELECT a FROM Arma a` (listar todos). Sin embargo, en cualquier aplicación real necesitamos **filtrar, buscar por relaciones, contar elementos o vaciar tablas completas**.

Para todo eso utilizamos **JPQL (*Jakarta Persistence Query Language*)**: el lenguaje de consultas de JPA.

---

## La regla de oro: JPQL frente a SQL

JPQL se parece mucho a SQL, pero con una diferencia fundamental: **en JPQL no se escriben nombres de tablas ni de columnas de MySQL, sino nombres de clases Java y de sus atributos** (respetando mayúsculas y minúsculas).

| En SQL (tablas y columnas) | En JPQL (clases y atributos Java) |
| :--- | :--- |
| `SELECT * FROM Arma WHERE rareza = 'EPICA'` | `SELECT a FROM Arma a WHERE a.rareza = :rareza` |
| `SELECT * FROM Personaje WHERE habilidad_id = 1` | `SELECT p FROM Personaje p WHERE p.habilidad.id = :idHab` |
| `SELECT * FROM Personaje WHERE tipo = 'GUERRERO'` | `SELECT g FROM Guerrero g` |

:::tip Consultas sobre subclases
En JPQL puedes consultar directamente una subclase de la herencia (`SELECT g FROM Guerrero g`) y Hibernate filtrará automáticamente por la columna discriminadora `tipo = 'GUERRERO'`.
:::

---

## Consultas con `TypedQuery` y parámetros nombrados

Para ejecutar consultas de lectura en un repositorio usaremos siempre **`em.createQuery(jpql, MiClase.class)`** (que devuelve una `TypedQuery<MiClase>` tipada) y pasaremos los valores con **parámetros nombrados (`:nombre`)** usando `setParameter(...)`:

* **Varios resultados:** `getResultList()` → devuelve una `List<T>` (si no encuentra nada, devuelve una lista vacía `[]`, nunca `null`).
* **Un único resultado:** evita `getSingleResult()` porque lanza una excepción (`NoResultException`) si no encuentra filas. Usa siempre esta **receta segura**:
  ```java
  .getResultStream().findFirst().orElse(null)
  ```

```java
// Varios resultados: armas de una rareza concreta
String jpql = "SELECT a FROM Arma a WHERE a.rareza = :rareza";
List<Arma> armas = em.createQuery(jpql, Arma.class)
        .setParameter("rareza", rareza)
        .getResultList();

// Un único resultado de forma segura: personaje por nombre
String jpql = "SELECT p FROM Personaje p WHERE p.nombre = :nombre";
Personaje p = em.createQuery(jpql, Personaje.class)
        .setParameter("nombre", nombre)
        .getResultStream()
        .findFirst()
        .orElse(null);
```

---

## Navegación por relaciones y `JOIN FETCH`

### Filtrar a través de relaciones (sin escribir `ON`)

Como en Java `Personaje` tiene atributos `habilidad` y `arma`, en JPQL puedes navegar directamente con el punto (`.`):

```java
// Personajes que tienen una habilidad concreta (por su nombre)
String jpql = "SELECT p FROM Personaje p WHERE p.habilidad.nombre = :nombreHab";

// Personaje que posee un arma concreta (por su id)
String jpql = "SELECT p FROM Personaje p WHERE p.arma.id = :idArma";
```

### ¿Y si una relación es `LAZY`? (`LEFT JOIN FETCH`)

En la Sesión 2 usamos `fetch = FetchType.EAGER` en `@ManyToMany` para evitar `LazyInitializationException`. Si en algún proyecto dejas una lista como **`LAZY`** (su valor por defecto), la forma limpia de cargarla antes de cerrar el `EntityManager` es añadir **`LEFT JOIN FETCH`**:

```java
// Trae cada Personaje junto con su lista de debilidades en una sola consulta
String jpql = "SELECT DISTINCT p FROM Personaje p LEFT JOIN FETCH p.debilidades";
```

---

## Contar registros (`COUNT`) y limitar resultados

### Contar registros (`COUNT`)

`COUNT` siempre devuelve un **`Long`** en JPQL:

```java
Long total = em.createQuery("SELECT COUNT(p) FROM Personaje p", Long.class)
        .getSingleResult();
```

### Limitar el número de resultados (`setMaxResults`)

Puedes limitar cuántas filas devuelve cualquier consulta con `setMaxResults(n)`:

```java
// Devuelve como máximo 3 armas
List<Arma> tresArmas = em.createQuery("SELECT a FROM Arma a", Arma.class)
        .setMaxResults(3)
        .getResultList();
```

---

## Borrado y actualización masiva (`DELETE` / `UPDATE`)

Cuando necesitas **vaciar una tabla completa** (por ejemplo, al iniciar una nueva partida o al vender todo un inventario) o eliminar varios registros que cumplan una condición, no hace falta borrarlos uno a uno en un bucle.

Basta con ejecutar un `DELETE` o `UPDATE` en JPQL con **`executeUpdate()`** (que devuelve el número de filas afectadas). Como modifica datos, **siempre debe ir dentro de una transacción**:

```java
// Borrar todos los personajes que no tienen arma equipada
em.getTransaction().begin();
int borrados = em.createQuery("DELETE FROM Personaje p WHERE p.arma IS NULL")
        .executeUpdate();
em.getTransaction().commit();
```

Y para vaciar una tabla entera de golpe:

```java
em.createQuery("DELETE FROM NombreEntidad").executeUpdate();
```

---

## Ejemplo completo en nuestra arquitectura

Añadimos las consultas JPQL a `PersonajeRepository`, las exponemos en `Juego` y las probamos desde `Main`.

### Nuevos métodos en `PersonajeRepository.java`

```java title="repository/PersonajeRepository.java (métodos JPQL añadidos)"
public Personaje buscarPorNombre(String nombre) {
    EntityManager em = JPAUtil.getInstancia().getEntityManager();
    try {
        String jpql = "SELECT p FROM Personaje p WHERE p.nombre = :nombre";
        return em.createQuery(jpql, Personaje.class)
                .setParameter("nombre", nombre)
                .getResultStream()
                .findFirst()
                .orElse(null);
    } finally {
        em.close();
    }
}

public List<Personaje> buscarPorHabilidad(String nombreHabilidad) {
    EntityManager em = JPAUtil.getInstancia().getEntityManager();
    try {
        String jpql = "SELECT p FROM Personaje p WHERE p.habilidad.nombre = :nombreHab";
        return em.createQuery(jpql, Personaje.class)
                .setParameter("nombreHab", nombreHabilidad)
                .getResultList();
    } finally {
        em.close();
    }
}

public List<Guerrero> obtenerGuerreros() {
    EntityManager em = JPAUtil.getInstancia().getEntityManager();
    try {
        return em.createQuery("SELECT g FROM Guerrero g", Guerrero.class).getResultList();
    } finally {
        em.close();
    }
}

public long contarPersonajes() {
    EntityManager em = JPAUtil.getInstancia().getEntityManager();
    try {
        return em.createQuery("SELECT COUNT(p) FROM Personaje p", Long.class)
                .getSingleResult();
    } finally {
        em.close();
    }
}

public int eliminarSinArma() {
    EntityManager em = JPAUtil.getInstancia().getEntityManager();
    try {
        em.getTransaction().begin();
        int borrados = em.createQuery("DELETE FROM Personaje p WHERE p.arma IS NULL")
                .executeUpdate();
        em.getTransaction().commit();
        return borrados;
    } catch (Exception e) {
        if (em.getTransaction().isActive()) {
            em.getTransaction().rollback();
        }
        System.err.println("Error al eliminar personajes sin arma: " + e.getMessage());
        return 0;
    } finally {
        em.close();
    }
}
```

### Métodos correspondientes en `Juego.java`

```java title="logica/Juego.java (métodos añadidos)"
public Personaje buscarPersonajePorNombre(String nombre) {
    return personajeRepo.buscarPorNombre(nombre);
}

public List<Personaje> buscarPersonajesPorHabilidad(String nombreHabilidad) {
    return personajeRepo.buscarPorHabilidad(nombreHabilidad);
}

public List<Guerrero> obtenerGuerreros() {
    return personajeRepo.obtenerGuerreros();
}

public long contarPersonajes() {
    return personajeRepo.contarPersonajes();
}

public int eliminarPersonajesSinArma() {
    return personajeRepo.eliminarSinArma();
}
```

### Prueba desde `Main.java`

```java title="Main.java (prueba de consultas JPQL)"
import logica.Juego;
import model.Guerrero;
import model.Personaje;

public class Main {
    public static void main(String[] args) {
        Juego juego = new Juego();

        // 1. Buscar un personaje por nombre
        System.out.println("==== BUSCAR POR NOMBRE ====");
        System.out.println(juego.buscarPersonajePorNombre("Lyra"));

        // 2. Filtrar por relación (nombre de su habilidad)
        System.out.println("\n==== PERSONAJES CON BOLA DE FUEGO ====");
        for (Personaje p : juego.buscarPersonajesPorHabilidad("Bola de fuego")) {
            System.out.println(p);
        }

        // 3. Consultar solo una subclase de la herencia
        System.out.println("\n==== SOLO GUERREROS ====");
        for (Guerrero g : juego.obtenerGuerreros()) {
            System.out.println(g);
        }

        // 4. Contar cuántos personajes hay en total (COUNT)
        System.out.println("\nTotal de personajes: " + juego.contarPersonajes());

        // 5. Borrado masivo con DELETE (creamos primero uno sin arma para probar)
        juego.crearMago("Merlin", null, 2, java.util.List.of(1), 150);
        int borrados = juego.eliminarPersonajesSinArma();
        System.out.println("\nPersonajes sin arma eliminados: " + borrados);

        juego.cerrar();
    }
}
```

---

## Resumen de plantillas JPQL para tus proyectos

| Necesidad | Plantilla JPQL |
| :--- | :--- |
| **Listar todos** | `SELECT p FROM Personaje p` |
| **Filtrar con parámetro** | `SELECT a FROM Arma a WHERE a.rareza = :rareza` |
| **Filtrar por relación** | `SELECT p FROM Personaje p WHERE p.habilidad.id = :id` |
| **Contar registros** | `SELECT COUNT(p) FROM Personaje p` |
| **Vaciar tabla / borrado masivo** | `DELETE FROM NombreEntidad` *(con `executeUpdate()` dentro de transacción)* |

</div>
