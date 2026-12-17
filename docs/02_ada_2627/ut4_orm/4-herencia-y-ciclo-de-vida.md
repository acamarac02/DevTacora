---
title: Herencia en JPA y ciclo de vida práctico
draft: true
sidebar_position: 4
description: Mapeo de herencia Single Table en JPA con discriminador sobre la base de datos rpg y nociones prácticas del ciclo de vida de entidades (persist, merge y remove).
keywords: [jpa, herencia, single table, discriminatorcolumn, discriminatorvalue, ciclo de vida, persist, merge, remove]
---

<div class="justify-text">

En la UT3 ya vimos cómo funciona la estrategia de **tabla única (*Single Table*)**: una sola tabla en MySQL guarda distintos subtipos de objetos usando una **columna discriminadora (`tipo`)** y dejando a `NULL` las columnas que no corresponden a cada subtipo.

En JDBC tuvimos que escribir `if`, `instanceof` y `stmt.setNull(...)` a mano. Con **JPA e Hibernate**, todo ese trabajo se resuelve con **tres anotaciones**.

---

## Base de datos ampliada (`rpg_herencia.sql`)

Ampliamos la tabla `Personaje` con la columna discriminadora `tipo` (`GUERRERO` o `MAGO`) y dos columnas específicas: `fuerza` (solo para guerreros) y `mana` (solo para magos):

| id | tipo | nombre | fuerza | mana | arma_id | habilidad_id |
| :---: | :---: | :--- | :---: | :---: | :---: | :---: |
| 1 | `GUERRERO` | Arthas | 90 | *NULL* | 1 | 1 |
| 2 | `MAGO` | Lyra | *NULL* | 120 | 2 | 2 |

```mermaid
classDiagram
    class Personaje {
        <<abstract>>
        #int id
        #String nombre
        #Arma arma
        #Habilidad habilidad
        #List~Debilidad~ debilidades
    }
    class Guerrero {
        -int fuerza
    }
    class Mago {
        -int mana
    }
    Personaje <|-- Guerrero
    Personaje <|-- Mago
```

:::info Descarga del script actualizado
Descarga e importa el script actualizado de la base de datos `rpg` con herencia:
* 📥 **<a href="/DevTacora/recursos/ada_ut4/rpg_herencia.sql" download="rpg_herencia.sql">Descargar rpg_herencia.sql</a>**
:::

---

## Herencia *Single Table* en JPA

Solo necesitamos añadir tres anotaciones entre la clase padre y las clases hijas:

| Dónde se coloca | Anotación | Qué indica a Hibernate |
| :--- | :--- | :--- |
| **Clase padre** (`Personaje`) | `@Inheritance(strategy = InheritanceType.SINGLE_TABLE)` | Todas las subclases se guardan en una sola tabla. |
| **Clase padre** (`Personaje`) | `@DiscriminatorColumn(name = "tipo", discriminatorType = DiscriminatorType.STRING)` | Qué columna indica el subtipo concreto de cada fila. |
| **Cada clase hija** (`Guerrero`, `Mago`) | `@DiscriminatorValue("GUERRERO")` | El valor exacto que guarda la columna `tipo` para esta subclase. |

### Clase padre abstracta: `Personaje.java`

Convertimos `Personaje` en `abstract` (con sus atributos `protected` para que las hijas puedan usarlos) y añadimos `@Inheritance` y `@DiscriminatorColumn`:

```java title="model/Personaje.java"
package model;

import jakarta.persistence.*;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "Personaje")
@Inheritance(strategy = InheritanceType.SINGLE_TABLE)
@DiscriminatorColumn(name = "tipo", discriminatorType = DiscriminatorType.STRING)
public abstract class Personaje {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    protected int id;

    protected String nombre;

    @OneToOne
    @JoinColumn(name = "arma_id")
    protected Arma arma;

    @ManyToOne
    @JoinColumn(name = "habilidad_id")
    protected Habilidad habilidad;

    @ManyToMany(fetch = FetchType.EAGER)
    @JoinTable(
        name = "Personaje_Debilidad",
        joinColumns = @JoinColumn(name = "personaje_id"),
        inverseJoinColumns = @JoinColumn(name = "debilidad_id")
    )
    protected List<Debilidad> debilidades = new ArrayList<>();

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
}
```

### Clases hijas: `Guerrero.java` y `Mago.java`

Cada subclase lleva `@Entity`, `@DiscriminatorValue("...")` y su atributo propio:

```java title="model/Guerrero.java"
package model;

import jakarta.persistence.DiscriminatorValue;
import jakarta.persistence.Entity;

@Entity
@DiscriminatorValue("GUERRERO")
public class Guerrero extends Personaje {

    private int fuerza;

    public Guerrero() {
    }

    public Guerrero(String nombre, Arma arma, Habilidad habilidad, int fuerza) {
        super(nombre, arma, habilidad);
        this.fuerza = fuerza;
    }

    public int getFuerza() { return fuerza; }
    public void setFuerza(int fuerza) { this.fuerza = fuerza; }

    @Override
    public String toString() {
        String nombreArma = (arma != null) ? arma.getNombre() : "Sin arma";
        return String.format("[GUERRERO] [%d] %s | Fuerza: %d | Arma: %s | Habilidad: %s",
                id, nombre, fuerza, nombreArma, habilidad.getNombre());
    }
}
```

```java title="model/Mago.java"
package model;

import jakarta.persistence.DiscriminatorValue;
import jakarta.persistence.Entity;

@Entity
@DiscriminatorValue("MAGO")
public class Mago extends Personaje {

    private int mana;

    public Mago() {
    }

    public Mago(String nombre, Arma arma, Habilidad habilidad, int mana) {
        super(nombre, arma, habilidad);
        this.mana = mana;
    }

    public int getMana() { return mana; }
    public void setMana(int mana) { this.mana = mana; }

    @Override
    public String toString() {
        String nombreArma = (arma != null) ? arma.getNombre() : "Sin arma";
        return String.format("[MAGO] [%d] %s | Maná: %d | Arma: %s | Habilidad: %s",
                id, nombre, mana, nombreArma, habilidad.getNombre());
    }
}
```

### Registrar las subclases en `persistence.xml`

No olvides añadir `Guerrero` y `Mago` en `src/main/resources/META-INF/persistence.xml`:

```xml title="src/main/resources/META-INF/persistence.xml"
<class>model.Arma</class>
<class>model.Habilidad</class>
<class>model.Debilidad</class>
<class>model.Personaje</class>
<class>model.Guerrero</class>
<class>model.Mago</class>
```

### La gran ventaja: `PersonajeRepository` NO cambia

A diferencia de JDBC, **no tienes que modificar ni una sola línea de `PersonajeRepository`**:
* Al ejecutar `obtenerTodos()`, Hibernate lee la columna `tipo` y devuelve una `List<Personaje>` que ya contiene objetos reales `Guerrero` y `Mago`.
* Al ejecutar `guardar(personaje)`, Hibernate detecta automáticamente si le pasas un `Guerrero` o un `Mago`, rellena la columna `tipo` y pone a `NULL` la columna que no corresponde.

En `Juego.java` basta con crear los métodos para dar de alta cada subtipo (por ejemplo `crearGuerrero(...)` y `crearMago(...)`), y en `Main.java` podemos probar el polimorfismo directamente:

```java title="Main.java (prueba de herencia)"
import logica.Juego;
import model.Guerrero;
import model.Mago;
import model.Personaje;

import java.util.List;

public class Main {
    public static void main(String[] args) {
        Juego juego = new Juego();

        // 1. Listar todos: Hibernate instancia Guerrero o Mago automáticamente
        System.out.println("==== PERSONAJES (POLIMORFISMO) ====");
        for (Personaje p : juego.obtenerPersonajes()) {
            System.out.println(p);
            if (p instanceof Guerrero g) {
                System.out.println("   -> Ataque físico disponible (fuerza: " + g.getFuerza() + ")");
            } else if (p instanceof Mago m) {
                System.out.println("   -> Hechizo disponible (maná: " + m.getMana() + ")");
            }
        }

        // 2. Guardar un nuevo Guerrero (Hibernate rellena tipo='GUERRERO' y mana=NULL)
        Personaje nuevo = juego.crearGuerrero("Thorin", 4, 1, List.of(1, 3), 95);
        System.out.println("\nNuevo personaje guardado: " + nuevo);

        // 3. Limpiar personaje de prueba
        juego.eliminarPersonaje(nuevo.getId());

        juego.cerrar();
    }
}
```

---

## Otras estrategias de herencia en JPA (resumen)

Además de `SINGLE_TABLE`, JPA ofrece otras dos estrategias por si alguna vez te las encuentras en otro proyecto:

| Estrategia | Cómo se guarda en MySQL | Cuándo se usa |
| :--- | :--- | :--- |
| **`SINGLE_TABLE`** *(la que usamos)* | **Una sola tabla** con columna discriminadora (`tipo`) y columnas específicas nulables. | La más rápida (no necesita `JOIN`) y la habitual en nuestros ejercicios y proyectos. |
| **`JOINED`** | Una tabla para la clase padre y una tabla aparte para cada subclase, unidas por clave foránea. | Cuando hay muchos atributos específicos y no se quieren columnas a `NULL`. |
| **`TABLE_PER_CLASS`** | Una tabla independiente y completa (repitiendo columnas comunes) para cada subclase. | Poco habitual; complica las consultas sobre la clase padre. |

---

## Ciclo de vida de las entidades (reglas prácticas)

En JPA, un objeto Java puede estar **conectado** a un `EntityManager` abierto (*managed*) o **desconectado** (*detached*, cuando el `EntityManager` que lo leyó ya se cerró).

Para no liarte, quédate con estas **3 reglas prácticas** al escribir tus repositorios:

| Situación | Qué método usar | Por qué |
| :--- | :--- | :--- |
| **1. Objeto nuevo** (aún no existe en MySQL) | `em.persist(obj)` | Hace el `INSERT` y rellena su `id` autogenerado. |
| **2. Objeto existente modificado** que viene de otro método (su `EntityManager` ya se cerró) | `em.merge(obj)` | Reconecta los cambios del objeto y ejecuta el `UPDATE`. |
| **3. Eliminar un objeto** | `em.find(Clase.class, id)` + `em.remove(encontrado)` | Si pasas a `em.remove()` un objeto traído por otro `EntityManager` ya cerrado, Hibernate lanza un error (*detached instance*). Buscarlo primero dentro de la misma transacción evita el fallo siempre. |

:::tip Modificación automática dentro de una misma transacción (*dirty checking*)
Si dentro de una transacción buscas un objeto con `em.find(...)` y llamas a uno de sus setters (`arma.setRareza(Rareza.EPICA)`), Hibernate detecta el cambio y lanza el `UPDATE` **automáticamente al hacer `commit()`**, sin necesidad de llamar a `merge()`.
:::

</div>
