---
title: Relaciones entre entidades
draft: true
sidebar_position: 3
description: Mapeo de relaciones 1:1, N:1, 1:N y N:M en JPA sobre la base de datos rpg, unidireccionalidad vs bidireccionalidad y carga LAZY vs EAGER.
keywords: [jpa, relaciones, onetoone, manytoone, onetomany, manytomany, joincolumn, jointable, lazy, eager]
---

<div class="justify-text">

En la sesión anterior trabajamos con una sola tabla independiente (`Arma`). Sin embargo, en cualquier base de datos real las tablas están conectadas entre sí mediante claves foráneas.

En nuestra base de datos **`rpg`**, la entidad **`Personaje`** reúne los **tres tipos de relaciones** que existen en JPA:

```mermaid
erDiagram
    Personaje |o--o| Arma : "1:1 (@OneToOne)"
    Personaje }o--|| Habilidad : "N:1 (@ManyToOne)"
    Personaje }o--o{ Debilidad : "N:M (@ManyToMany)"
```

---

## Las 4 anotaciones de relaciones en JPA

En Java no guardamos `int armaId` ni `int habilidadId`: guardamos **referencias directas a los objetos** (composición, igual que vimos en la UT3). Para indicarle a Hibernate qué tipo de relación es, usamos estas anotaciones:

| Relación en BD | Anotación en Java | Anotación de enlace | Ejemplo en `rpg` |
| :--- | :--- | :--- | :--- |
| **1 : 1** | `@OneToOne` | `@JoinColumn(name = "arma_id")` | Un `Personaje` posee un `Arma`. |
| **N : 1** | `@ManyToOne` | `@JoinColumn(name = "habilidad_id")` | Muchos `Personaje`s comparten una `Habilidad`. |
| **1 : N** *(inversa)* | `@OneToMany(mappedBy = "...")` | *(Ninguna, la FK está en el otro lado)* | Una `Habilidad` tiene una `List<Personaje>`. |
| **N : M** | `@ManyToMany` | `@JoinTable(name = "...", ...)` | Un `Personaje` tiene varias `Debilidad`es (tabla intermedia `Personaje_Debilidad`). |

:::tip Regla fácil para no equivocarte
La anotación **`@JoinColumn`** se pone **siempre** en la clase cuya tabla tiene la columna `FOREIGN KEY` (en nuestro caso, `Personaje`, que tiene `arma_id` y `habilidad_id`).
:::

---

## ¿Unidireccional o bidireccional?

Una relación puede navegarse en un solo sentido o en los dos:

* **Unidireccional:** solo `Personaje` tiene un atributo `Habilidad`. Desde un personaje puedes hacer `personaje.getHabilidad()`, pero `Habilidad` no sabe qué personajes la tienen.
* **Bidireccional:** además, `Habilidad` tendría una lista de personajes anotada con `@OneToMany(mappedBy = "habilidad")`. El valor de `mappedBy` es el **nombre exacto del atributo** en la otra clase (`Personaje`).

```java
// Ejemplo opcional de lado inverso (solo si necesitases navegar desde Habilidad a Personajes)
@OneToMany(mappedBy = "habilidad")
private List<Personaje> personajes = new ArrayList<>();
```

:::info Regla de oro para tus proyectos
**Empieza siempre haciendo la relación unidireccional** desde la clase desde la que vas a consultar los datos. Añade el otro lado con `mappedBy` **solo si realmente necesitas navegar al revés**. Así evitarás código innecesario y errores.
:::

:::warning Cuidado con `toString()` en relaciones bidireccionales
Si haces una relación bidireccional, **nunca imprimas los dos objetos mutuamente en sus `toString()`** (por ejemplo, `Personaje` imprime `Habilidad` y `Habilidad` imprime su lista de `Personaje`), porque entrarían en un bucle infinito (`StackOverflowError`).
:::

---

## Entidades del modelo `rpg`

Además de `Arma` y `Rareza` (creadas en la Sesión 1), añadimos `Habilidad`, `Debilidad` y `Personaje`.

### `Habilidad.java` y `Debilidad.java`

Como de momento nuestras relaciones serán unidireccionales desde `Personaje`, estas dos entidades son muy sencillas:

```java title="model/Habilidad.java"
package model;

import jakarta.persistence.*;

@Entity
@Table(name = "Habilidad")
public class Habilidad {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private int id;

    private String nombre;
    private String descripcion;

    public Habilidad() {
    }

    public Habilidad(String nombre, String descripcion) {
        this.nombre = nombre;
        this.descripcion = descripcion;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }

    public String getDescripcion() { return descripcion; }
    public void setDescripcion(String descripcion) { this.descripcion = descripcion; }

    @Override
    public String toString() {
        return nombre;
    }
}
```

```java title="model/Debilidad.java"
package model;

import jakarta.persistence.*;

@Entity
@Table(name = "Debilidad")
public class Debilidad {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private int id;

    private String nombre;
    private String descripcion;

    public Debilidad() {
    }

    public Debilidad(String nombre, String descripcion) {
        this.nombre = nombre;
        this.descripcion = descripcion;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }

    public String getDescripcion() { return descripcion; }
    public void setDescripcion(String descripcion) { this.descripcion = descripcion; }

    @Override
    public String toString() {
        return nombre;
    }
}
```

### `Personaje.java` (con las tres relaciones)

Fíjate en cómo se mapea cada relación y en que **no hace falta crear una clase Java para la tabla intermedia `Personaje_Debilidad`**: basta con describirla en `@JoinTable`, donde cada parámetro indica lo siguiente:

* **`name`:** el nombre exacto de la tabla intermedia en MySQL (`"Personaje_Debilidad"`).
* **`joinColumns`:** la columna clave foránea que apunta a **esta misma clase** donde estás escribiendo la anotación (`personaje_id`, porque estamos dentro de `Personaje`).
* **`inverseJoinColumns`:** la columna clave foránea que apunta a **la otra clase** de la relación (`debilidad_id`, porque el atributo es `List<Debilidad>`).

```java title="model/Personaje.java"
package model;

import jakarta.persistence.*;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "Personaje")
public class Personaje {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private int id;

    private String nombre;

    // Relación 1:1 con Arma (FK arma_id en la tabla Personaje)
    @OneToOne
    @JoinColumn(name = "arma_id")
    private Arma arma;

    // Relación N:1 con Habilidad (FK habilidad_id en la tabla Personaje)
    @ManyToOne
    @JoinColumn(name = "habilidad_id")
    private Habilidad habilidad;

    // Relación N:M con Debilidad (tabla intermedia Personaje_Debilidad)
    @ManyToMany(fetch = FetchType.EAGER)
    @JoinTable(
        name = "Personaje_Debilidad",
        joinColumns = @JoinColumn(name = "personaje_id"),
        inverseJoinColumns = @JoinColumn(name = "debilidad_id")
    )
    private List<Debilidad> debilidades = new ArrayList<>();

    public Personaje() {
    }

    public Personaje(String nombre, Arma arma, Habilidad habilidad) {
        this.nombre = nombre;
        this.arma = arma;
        this.habilidad = habilidad;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }

    public Arma getArma() { return arma; }
    public void setArma(Arma arma) { this.arma = arma; }

    public Habilidad getHabilidad() { return habilidad; }
    public void setHabilidad(Habilidad habilidad) { this.habilidad = habilidad; }

    public List<Debilidad> getDebilidades() { return debilidades; }
    public void setDebilidades(List<Debilidad> debilidades) { this.debilidades = debilidades; }

    @Override
    public String toString() {
        String nombreArma = (arma != null) ? arma.getNombre() : "Sin arma";
        String nombreHab = (habilidad != null) ? habilidad.getNombre() : "Sin habilidad";
        return String.format("[%d] %s | Arma: %s | Habilidad: %s", id, nombre, nombreArma, nombreHab);
    }
}
```

### Actualizar `persistence.xml`

Cada vez que añadimos nuevas entidades al proyecto, debemos registrarlas en `src/main/resources/META-INF/persistence.xml`:

```xml title="src/main/resources/META-INF/persistence.xml"
<class>model.Arma</class>
<class>model.Habilidad</class>
<class>model.Debilidad</class>
<class>model.Personaje</class>
```

---

## Carga `LAZY` vs. `EAGER` y el error `LazyInitializationException`

Cuando cargas un `Personaje` de la base de datos, Hibernate decide automáticamente qué relaciones traer al instante y cuáles dejar "pendientes":

* **`EAGER` (inmediata):** trae el objeto relacionado al momento. Es el valor por defecto en **`@OneToOne`** y **`@ManyToOne`** (al cargar un `Personaje`, ya vienen cargados su `Arma` y su `Habilidad`).
* **`LAZY` (perezosa):** **no** trae la lista de relacionados hasta que llamas a `.getDebilidades()`. Es el valor por defecto en **`@OneToMany`** y **`@ManyToMany`** para no saturar la memoria.

:::danger El error más frecuente en Hibernate: `LazyInitializationException`
Si dejas `@ManyToMany` con su valor por defecto (`LAZY`), al cerrar el `EntityManager` en el repositorio y llamar después a `personaje.getDebilidades()` desde `Main` o `Juego`, saltará **`LazyInitializationException`** porque la conexión ya está cerrada.

**Solución sencilla:** añadir **`fetch = FetchType.EAGER`** en la anotación `@ManyToMany(fetch = FetchType.EAGER)`. Así Hibernate trae la lista al cargar el personaje y podrás llamar a `getDebilidades()` sin problemas. *(En aplicaciones grandes con miles de registros se suele mantener `LAZY` y cargar la lista solo cuando hace falta con `JOIN FETCH` en JPQL).*
:::

---

## Repositorio: `PersonajeRepository.java`

Gracias a `fetch = FetchType.EAGER`, el repositorio de `Personaje` tiene **exactamente la misma estructura sencilla** que `ArmaRepository` de la Sesión 1:

```java title="repository/PersonajeRepository.java"
package repository;

import bbdd.JPAUtil;
import jakarta.persistence.EntityManager;
import model.Personaje;

import java.util.List;

public class PersonajeRepository {

    public List<Personaje> obtenerTodos() {
        EntityManager em = JPAUtil.getInstancia().getEntityManager();
        try {
            return em.createQuery("SELECT p FROM Personaje p", Personaje.class).getResultList();
        } finally {
            em.close();
        }
    }

    public Personaje buscarPorId(int id) {
        EntityManager em = JPAUtil.getInstancia().getEntityManager();
        try {
            return em.find(Personaje.class, id);
        } finally {
            em.close();
        }
    }

    public void guardar(Personaje personaje) {
        EntityManager em = JPAUtil.getInstancia().getEntityManager();
        try {
            em.getTransaction().begin();
            em.persist(personaje);
            em.getTransaction().commit();
        } catch (Exception e) {
            if (em.getTransaction().isActive()) {
                em.getTransaction().rollback();
            }
            System.err.println("Error al guardar el personaje: " + e.getMessage());
        } finally {
            em.close();
        }
    }

    public boolean eliminar(int id) {
        EntityManager em = JPAUtil.getInstancia().getEntityManager();
        try {
            em.getTransaction().begin();
            Personaje personaje = em.find(Personaje.class, id);
            if (personaje == null) {
                em.getTransaction().rollback();
                return false;
            }
            em.remove(personaje);
            em.getTransaction().commit();
            return true;
        } catch (Exception e) {
            if (em.getTransaction().isActive()) {
                em.getTransaction().rollback();
            }
            System.err.println("Error al eliminar el personaje: " + e.getMessage());
            return false;
        } finally {
            em.close();
        }
    }
}
```

:::info Repositorios auxiliares (`HabilidadRepository` y `DebilidadRepository`)
Para poder asignar una `Habilidad` o una `Debilidad` existente a un `Personaje` nuevo, solo necesitamos dos repositorios muy pequeños con `buscarPorId(int id)` (exactamente igual que `ArmaRepository.buscarPorId`).
:::

---

## Ampliando `Juego.java` y probando en `Main.java`

En `Juego` añadimos los nuevos repositorios y los métodos para listar y crear personajes con sus relaciones:

```java title="logica/Juego.java (métodos añadidos)"
// Atributos añadidos en Juego:
private final PersonajeRepository personajeRepo = new PersonajeRepository();
private final HabilidadRepository habilidadRepo = new HabilidadRepository();
private final DebilidadRepository debilidadRepo = new DebilidadRepository();

public List<Personaje> obtenerPersonajes() {
    return personajeRepo.obtenerTodos();
}

public Personaje crearPersonaje(String nombre, Integer idArma, int idHabilidad, List<Integer> idsDebilidades) {
    Habilidad habilidad = habilidadRepo.buscarPorId(idHabilidad);
    if (habilidad == null) {
        return null; // Regla de negocio: la habilidad es obligatoria
    }

    Arma arma = (idArma != null) ? armaRepo.buscarPorId(idArma) : null;
    Personaje nuevo = new Personaje(nombre, arma, habilidad);

    for (int idDeb : idsDebilidades) {
        Debilidad deb = debilidadRepo.buscarPorId(idDeb);
        if (deb != null) {
            nuevo.getDebilidades().add(deb);
        }
    }

    personajeRepo.guardar(nuevo);
    return nuevo;
}

public boolean eliminarPersonaje(int id) {
    return personajeRepo.eliminar(id);
}
```

Y desde `Main` probamos a listar todos los personajes (viendo su arma, habilidad y debilidades) y a crear un personaje nuevo usando el arma libre (`id = 4`, *Hacha del dragón*), la habilidad `1` y las debilidades `1` y `3`:

```java title="Main.java (prueba de relaciones)"
import logica.Juego;
import model.Personaje;

import java.util.List;

public class Main {
    public static void main(String[] args) {
        Juego juego = new Juego();

        // 1. Listar todos los personajes con sus relaciones
        System.out.println("==== PERSONAJES ====");
        for (Personaje p : juego.obtenerPersonajes()) {
            System.out.println(p + " | Debilidades: " + p.getDebilidades());
        }

        // 2. Crear un personaje nuevo con Arma (1:1), Habilidad (N:1) y Debilidades (N:M)
        Personaje nuevo = juego.crearPersonaje("Talia", 4, 1, List.of(1, 3));
        System.out.println("\nPersonaje creado: " + nuevo + " | Debilidades: " + nuevo.getDebilidades());

        // 3. Eliminar el personaje de prueba (observa que Arma, Habilidad y Debilidad siguen intactas)
        juego.eliminarPersonaje(nuevo.getId());

        juego.cerrar();
    }
}
```

Fíjate en la consola al ejecutar el paso 2: Hibernate realiza automáticamente el `INSERT` en `Personaje` y los dos `INSERT` en la tabla intermedia `Personaje_Debilidad`. Y al ejecutar el paso 3, borra el personaje y sus filas de `Personaje_Debilidad`, dejando intactas las tablas `Arma`, `Habilidad` y `Debilidad`.

</div>
