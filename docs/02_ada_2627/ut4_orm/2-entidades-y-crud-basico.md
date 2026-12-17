---
title: Entidades y operaciones CRUD
draft: true
sidebar_position: 2
description: Mapeo básico de clases Java a tablas con anotaciones JPA, enumerados y operaciones CRUD con EntityManager y transacciones.
keywords: [jpa, entity, table, id, generatedvalue, column, enumerated, crud, entitymanager, transacciones]
---

<div class="justify-text">

Una vez configurado Hibernate, el siguiente paso es indicar cómo se corresponde cada clase Java con su tabla de MySQL (lo que llamamos **entidad**) y realizar las cuatro operaciones básicas (**CRUD**): leer, insertar, modificar y eliminar.

Para empezar de forma sencilla, trabajaremos con la tabla **`Arma`** de la base de datos `rpg`:

```sql
CREATE TABLE Arma (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    descripcion TEXT,
    rareza ENUM('COMUN', 'RARA', 'EPICA') NOT NULL
);
```

---

## Cómo mapear una clase a una tabla (Entidad JPA)

Para que Hibernate reconozca una clase Java como tabla de la base de datos, debe cumplir **dos reglas obligatorias**:
1. Llevar la anotación **`@Entity`** encima de la clase y **`@Id`** en su clave primaria.
2. Tener un **constructor vacío** (`public Arma() {}`), ya que Hibernate lo usa internamente para crear los objetos cuando lee filas de MySQL.

Además, usaremos estas anotaciones básicas:

| Anotación | Para qué sirve |
| :--- | :--- |
| **`@Entity`** | Indica que la clase representa una tabla en la base de datos. |
| **`@Table(name = "Arma")`** | Indica el nombre exacto de la tabla en MySQL. |
| **`@Id`** | Marca el atributo que es clave primaria (`PRIMARY KEY`). |
| **`@GeneratedValue(strategy = GenerationType.IDENTITY)`** | Indica que el ID es `AUTO_INCREMENT` en MySQL. |
| **`@Column(name = "...")`** | Solo hace falta si el nombre de la columna en MySQL es distinto al del atributo en Java (por ejemplo, `precio_compra` frente a `precioCompra`). Si se llaman igual, se puede omitir. |
| **`@Enumerated(EnumType.STRING)`** | Guarda el nombre exacto del `enum` (`"COMUN"`, `"RARA"`, `"EPICA"`) en lugar de un número. |

:::warning ¡No olvides `EnumType.STRING`!
Si mapeas un `enum` sin `@Enumerated(EnumType.STRING)`, Hibernate intentará guardar números (`0`, `1`, `2`) y fallará al coincidir con el `ENUM` de texto de MySQL.
:::

### Enumerado `Rareza.java` y entidad `Arma.java`

```java title="model/Rareza.java"
package model;

public enum Rareza {
    COMUN, RARA, EPICA
}
```

```java title="model/Arma.java"
package model;

import jakarta.persistence.*;

@Entity
@Table(name = "Arma")
public class Arma {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private int id;

    private String nombre;

    private String descripcion;

    @Enumerated(EnumType.STRING)
    private Rareza rareza;

    // Constructor vacío OBLIGATORIO para Hibernate
    public Arma() {
    }

    // Constructor sin id (para crear armas nuevas)
    public Arma(String nombre, String descripcion, Rareza rareza) {
        this.nombre = nombre;
        this.descripcion = descripcion;
        this.rareza = rareza;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getNombre() { return nombre; }
    public void setNombre(String nombre) { this.nombre = nombre; }

    public String getDescripcion() { return descripcion; }
    public void setDescripcion(String descripcion) { this.descripcion = descripcion; }

    public Rareza getRareza() { return rareza; }
    public void setRareza(Rareza rareza) { this.rareza = rareza; }

    @Override
    public String toString() {
        return String.format("[%d] %s (%s) - %s", id, nombre, rareza, descripcion);
    }
}
```

---

## Operaciones CRUD

Con `EntityManager` ya no escribimos SQL para las operaciones básicas. Todo se reduce a **cuatro métodos**:

| Operación | Método de `EntityManager` | ¿Necesita transacción? | Qué hace |
| :--- | :--- | :---: | :--- |
| **Leer por ID** | `em.find(Arma.class, id)` | No | Devuelve el objeto `Arma` o `null` si no existe. |
| **Listar todos** | `em.createQuery("SELECT a FROM Arma a", Arma.class).getResultList()` | No | Devuelve una `List<Arma>` con todos los registros de la tabla *(usa JPQL, lo veremos a fondo más adelante)*. |
| **Insertar** | `em.persist(arma)` | **Sí** | Hace un `INSERT` y rellena automáticamente el `id` del objeto. |
| **Actualizar** | `em.merge(arma)` | **Sí** | Hace un `UPDATE` con los nuevos datos de un objeto existente. |
| **Eliminar** | `em.remove(arma)` | **Sí** | Hace un `DELETE` de ese registro en la base de datos. |

### Regla fija para las transacciones

Siempre que vayamos a **modificar datos** (`persist`, `merge` o `remove`), debemos envolver la operación en una transacción:
1. Abrir `EntityManager` con `JPAUtil.getInstancia().getEntityManager()`.
2. Iniciar la transacción con `em.getTransaction().begin()`.
3. Ejecutar la operación y confirmar con `em.getTransaction().commit()`.
4. Si ocurre un error (`catch`), deshacer cambios con `rollback()`.
5. Cerrar siempre el `EntityManager` en el `finally`.

---

## Arquitectura de los proyectos

Al igual que venimos trabajando en unidades anteriores, mantenemos una separación clara en **tres capas** para que el código esté ordenado y sea fácil de mantener:

```mermaid
graph LR
    M["Main (Consola / Menú)"] -->|"Pide acciones"| L["Juego (Lógica de negocio)"]
    L -->|"Consulta / guarda datos"| R["ArmaRepository (Acceso a datos)"]
    R -->|"JPAUtil / Hibernate"| BD[("MySQL")]
```

```text
src/main/java/
├── bbdd/
│   └── JPAUtil.java             # Singleton con EntityManagerFactory
├── model/
│   ├── Arma.java                # Entidad JPA
│   └── Rareza.java              # Enumerado
├── repository/
│   └── ArmaRepository.java      # Acceso a datos (solo JPA/Hibernate)
├── logica/
│   └── Juego.java               # Lógica de negocio (reglas y validaciones)
└── Main.java                    # Interacción con el usuario (menú / pruebas)
```

* **`Main`:** solo muestra información por pantalla y llama a `Juego`. No toca la base de datos ni el `EntityManager`.
* **`Juego` (lógica de negocio):** aplica las reglas y validaciones del programa (por ejemplo, comprobar que un arma existe antes de modificarla o borrarla) y se apoya en los repositorios.
* **`ArmaRepository` (acceso a datos):** solo ejecuta operaciones de JPA/Hibernate sobre la tabla `Arma`.

---

## Capa de acceso a datos: `ArmaRepository.java`

Agrupamos todo el acceso a datos de la tabla `Arma` en su repositorio:

```java title="repository/ArmaRepository.java"
package repository;

import bbdd.JPAUtil;
import jakarta.persistence.EntityManager;
import model.Arma;

import java.util.List;

public class ArmaRepository {

    // READ (listar todas): no necesita transacción
    public List<Arma> obtenerTodas() {
        EntityManager em = JPAUtil.getInstancia().getEntityManager();
        try {
            return em.createQuery("SELECT a FROM Arma a", Arma.class).getResultList();
        } finally {
            em.close();
        }
    }

    // READ (buscar por ID): no necesita transacción
    public Arma buscarPorId(int id) {
        EntityManager em = JPAUtil.getInstancia().getEntityManager();
        try {
            return em.find(Arma.class, id);
        } finally {
            em.close();
        }
    }

    // CREATE (insertar)
    public void guardar(Arma arma) {
        EntityManager em = JPAUtil.getInstancia().getEntityManager();
        try {
            em.getTransaction().begin();
            em.persist(arma);
            em.getTransaction().commit();
        } catch (Exception e) {
            if (em.getTransaction().isActive()) {
                em.getTransaction().rollback();
            }
            System.err.println("Error al guardar el arma: " + e.getMessage());
        } finally {
            em.close();
        }
    }

    // UPDATE (modificar)
    public void actualizar(Arma arma) {
        EntityManager em = JPAUtil.getInstancia().getEntityManager();
        try {
            em.getTransaction().begin();
            em.merge(arma);
            em.getTransaction().commit();
        } catch (Exception e) {
            if (em.getTransaction().isActive()) {
                em.getTransaction().rollback();
            }
            System.err.println("Error al actualizar el arma: " + e.getMessage());
        } finally {
            em.close();
        }
    }

    // DELETE (eliminar por ID): devuelve true si existía y se borró
    public boolean eliminar(int id) {
        EntityManager em = JPAUtil.getInstancia().getEntityManager();
        try {
            em.getTransaction().begin();
            Arma arma = em.find(Arma.class, id);
            if (arma == null) {
                em.getTransaction().rollback();
                return false;
            }
            em.remove(arma);
            em.getTransaction().commit();
            return true;
        } catch (Exception e) {
            if (em.getTransaction().isActive()) {
                em.getTransaction().rollback();
            }
            System.err.println("Error al eliminar el arma: " + e.getMessage());
            return false;
        } finally {
            em.close();
        }
    }
}
```

:::tip ¿Por qué buscamos el arma con `find()` antes de hacer `remove()`?
Hibernate solo permite borrar objetos que hayan sido cargados por el **mismo** `EntityManager` que está ejecutando la transacción. Buscarla primero por `id` y luego borrarla es la forma más segura de evitar errores.
:::

---

## Capa de lógica de negocio: `Juego.java`

Esta clase actúa de intermediaria entre `Main` y los repositorios. No contiene ningún `EntityManager`, solo trabaja con objetos Java y llama a `ArmaRepository`:

```java title="logica/Juego.java"
package logica;

import bbdd.JPAUtil;
import model.Arma;
import model.Rareza;
import repository.ArmaRepository;

import java.util.List;

public class Juego {

    private ArmaRepository armaRepo;

    public Juego() {
        this.armaRepo = new ArmaRepository();
    }

    public List<Arma> obtenerArmas() {
        return armaRepo.obtenerTodas();
    }

    public Arma buscarArma(int id) {
        return armaRepo.buscarPorId(id);
    }

    public Arma crearArma(String nombre, String descripcion, Rareza rareza) {
        Arma nueva = new Arma(nombre, descripcion, rareza);
        armaRepo.guardar(nueva);
        return nueva;
    }

    public boolean modificarArma(int id, Rareza nuevaRareza, String nuevaDescripcion) {
        Arma arma = armaRepo.buscarPorId(id);
        if (arma == null) {
            return false; // Regla de negocio: si no existe, no se modifica
        }
        arma.setRareza(nuevaRareza);
        arma.setDescripcion(nuevaDescripcion);
        armaRepo.actualizar(arma);
        return true;
    }

    public boolean eliminarArma(int id) {
        return armaRepo.eliminar(id);
    }

    public void cerrar() {
        JPAUtil.getInstancia().cerrar();
    }
}
```

---

## Programa principal: `Main.java`

`Main` únicamente interactúa con `Juego`, manteniendo el código muy limpio:

```java title="Main.java"
import logica.Juego;
import model.Arma;
import model.Rareza;

import java.util.List;

public class Main {
    public static void main(String[] args) {
        Juego juego = new Juego();

        // 1. Listar todas las armas
        System.out.println("==== TODAS LAS ARMAS ====");
        List<Arma> armas = juego.obtenerArmas();
        for (Arma a : armas) {
            System.out.println(a);
        }

        // 2. Buscar un arma existente (id = 1)
        System.out.println("\nEncontrada: " + juego.buscarArma(1));

        // 3. Crear un arma nueva
        Arma nueva = juego.crearArma("Martillo de trueno", "Golpea con fuerza eléctrica.", Rareza.EPICA);
        System.out.println("Creada con ID generado: " + nueva.getId());

        // 4. Modificar el arma creada
        if (juego.modificarArma(nueva.getId(), Rareza.RARA, "Versión mejorada con mango reforzado.")) {
            System.out.println("Actualizada: " + juego.buscarArma(nueva.getId()));
        }

        // 5. Eliminar el arma de prueba
        if (juego.eliminarArma(nueva.getId())) {
            System.out.println("Arma eliminada correctamente.");
        }

        // Cerrar la factoría una única vez al salir del programa
        juego.cerrar();
    }
}
```

:::tip ¿De dónde sale `nueva.getId()` si nunca llamamos a `setId()`?
Al usar `@GeneratedValue(strategy = GenerationType.IDENTITY)`, cuando se ejecuta `em.persist(arma)` y se confirma la transacción, **Hibernate recoge automáticamente el ID autogenerado por MySQL y lo asigna dentro del propio objeto `nueva`**. Así nos ahorramos todo el código de `RETURN_GENERATED_KEYS` que teníamos que escribir en JDBC.
:::

Al ejecutar este `Main`, verás en la consola las sentencias `SELECT`, `INSERT`, `UPDATE` y `DELETE` que Hibernate ha generado automáticamente por ti.

</div>
