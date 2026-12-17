---
title: ORM, JPA e Hibernate
draft: true
sidebar_position: 1
description: Qué es un ORM, diferencia entre JPA e Hibernate, configuración en Maven, archivo persistence.xml y gestor Singleton JPAUtil.
keywords: [orm, jpa, hibernate, persistence.xml, entitymanagerfactory, singleton, maven]
---

<div class="justify-text">

En la unidad anterior aprendimos a conectar Java con MySQL usando **JDBC**. Aunque funciona bien, habrás comprobado que obliga a escribir mucho código repetitivo: montar consultas SQL a mano, recorrer `ResultSet` columna por columna y convertir manualmente cada fila en un objeto Java.

Para evitar todo ese trabajo repetitivo, en el desarrollo profesional utilizamos herramientas **ORM**.

---

## ¿Qué es un ORM? JPA frente a Hibernate

Un **ORM (*Object-Relational Mapping*)** es una herramienta que traduce automáticamente entre **objetos de Java** y **tablas de una base de datos relacional**. En lugar de escribir `INSERT`, `UPDATE` o `SELECT` para todo, trabajaremos directamente con objetos y el ORM generará el SQL por debajo.

```mermaid
graph LR
    A["Tu aplicación Java (Objetos)"] -->|"Usa anotaciones e interfaces"| B["JPA (Estándar)"]
    B -->|"Implementado por"| C["Hibernate (Motor ORM)"]
    C -->|"Genera SQL y usa JDBC"| D[("MySQL en Docker")]
```

Es importante distinguir dos nombres que verás constantemente juntos:

* **JPA (*Jakarta Persistence API*):** es el **estándar oficial** de Java. Define las anotaciones (`@Entity`, `@Id`, etc.) y las interfaces (`EntityManager`) que escribimos en nuestro código (`jakarta.persistence.*`).
* **Hibernate:** es la **librería real** que implementa JPA y hace el trabajo de traducir nuestros objetos a sentencias SQL para MySQL.

---

## Base de datos de ejemplo (`rpg.sql`)

Durante toda esta unidad trabajaremos con una pequeña base de datos de un videojuego RPG (`rpg`) cuyo diagrama entidad-relación es el siguiente:

```mermaid
erDiagram
    Personaje {
        INT id PK
        VARCHAR nombre
        INT arma_id FK
        INT habilidad_id FK
    }
    Arma {
        INT id PK
        VARCHAR nombre
        TEXT descripcion
        ENUM rareza
    }
    Habilidad {
        INT id PK
        VARCHAR nombre
        TEXT descripcion
    }
    Debilidad {
        INT id PK
        VARCHAR nombre
        TEXT descripcion
    }

    Personaje |o--o| Arma : "posee 1:1"
    Personaje }o--|| Habilidad : "tiene N:1"
    Personaje }o--o{ Debilidad : "tiene N:M"
```

:::info Descarga del script de base de datos
Descarga el script con las tablas y los datos de prueba e impórtalo en tu servidor MySQL de Docker:
* 📥 **<a href="/DevTacora/recursos/ada_ut4/rpg.sql" download="rpg.sql">Descargar rpg.sql</a>**
:::

---

## Dependencias en Maven (`pom.xml`)

Como ya sabes usar Maven y el conector de MySQL de la UT3, solo tenemos que añadir la librería de **Hibernate** en el archivo `pom.xml`:

```xml title="pom.xml"
<dependencies>
    <!-- Conector oficial de MySQL (ya conocido de UT3) -->
    <dependency>
        <groupId>com.mysql</groupId>
        <artifactId>mysql-connector-j</artifactId>
        <version>8.3.0</version>
    </dependency>

    <!-- Hibernate (incluye JPA / Jakarta Persistence) -->
    <dependency>
        <groupId>org.hibernate.orm</groupId>
        <artifactId>hibernate-core</artifactId>
        <version>6.4.4.Final</version>
    </dependency>
</dependencies>
```

Recuerda recargar el proyecto Maven en IntelliJ tras guardar los cambios.

---

## El archivo de configuración `persistence.xml`

Hibernate necesita un archivo de configuración para saber a qué base de datos conectarse y cómo comportarse. Debe crearse **exactamente** en la siguiente ruta dentro de tu proyecto Maven:

```text
src/main/resources/META-INF/persistence.xml
```

Esta es la plantilla base que utilizaremos:

```xml title="src/main/resources/META-INF/persistence.xml"
<?xml version="1.0" encoding="UTF-8"?>
<persistence xmlns="https://jakarta.ee/xml/ns/persistence"
             version="3.0">

    <!-- Nombre de la unidad de persistencia (lo usaremos en Java) -->
    <persistence-unit name="rpgPU">

        <!-- Clases entidad que va a gestionar Hibernate -->
        <class>model.Arma</class>

        <properties>
            <!-- Datos de conexión a MySQL en Docker (igual que en UT3) -->
            <property name="jakarta.persistence.jdbc.driver" value="com.mysql.cj.jdbc.Driver"/>
            <property name="jakarta.persistence.jdbc.url"
                      value="jdbc:mysql://localhost:2000/rpg?useSSL=false&amp;allowPublicKeyRetrieval=true&amp;serverTimezone=UTC"/>
            <property name="jakarta.persistence.jdbc.user" value="root"/>
            <property name="jakarta.persistence.jdbc.password" value="root"/>

            <!-- Muestra en consola el SQL que genera Hibernate (útil para depurar) -->
            <property name="hibernate.show_sql" value="true"/>
            <property name="hibernate.format_sql" value="true"/>

            <!-- NO modificar ni borrar la estructura de la base de datos -->
            <property name="hibernate.hbm2ddl.auto" value="none"/>
        </properties>

    </persistence-unit>
</persistence>
```

:::warning ¡Ojo con dos detalles en `persistence.xml`!
1. En XML el carácter `&` de la URL debe escribirse como **`&amp;`**.
2. La propiedad **`hibernate.hbm2ddl.auto`** controla si Hibernate puede tocar tus tablas:
   * **`none`** *(recomendado cuando la BD ya viene creada por un script SQL)*: no crea ni modifica tablas.
   * **`validate`**: comprueba que tus clases encajan exactamente con las tablas (puede fallar por diferencias menores de tipos como `ENUM` o `TEXT`).
   * **`create` / `create-drop`**: **borra tus tablas y todos sus datos** cada vez que arrancas el programa. ¡No los uses cuando trabajes con bases de datos ya cargadas!
:::

---

## Gestor de conexiones con Singleton: `JPAUtil`

En la UT3 aprendimos el **patrón Singleton** para no abrir conexiones pesadas continuamente. En JPA aplicamos exactamente la misma idea con dos piezas:

| Componente | Equivalente en UT3 | Ciclo de vida |
| :--- | :--- | :--- |
| **`EntityManagerFactory`** | `Connection` única del Singleton | Es pesado. Se crea **una sola vez** al arrancar la app y se cierra al salir. |
| **`EntityManager`** | `PreparedStatement` | Es ligero. Se abre **uno nuevo para cada operación** y se cierra al terminar. |

Creamos una clase auxiliar `JPAUtil` en el paquete `bbdd` siguiendo **exactamente la misma estructura Singleton** que usamos con `ConexionBD` en la UT3:

```java title="bbdd/JPAUtil.java"
package bbdd;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import jakarta.persistence.Persistence;

import java.util.logging.Level;
import java.util.logging.Logger;

public class JPAUtil {

    // Debe coincidir con el atributo name="..." de persistence.xml
    private static final String UNIDAD_PERSISTENCIA = "rpgPU";

    // Atributo estático con la única instancia (Singleton)
    private static JPAUtil instancia;

    // Factoría única compartida en toda la aplicación
    private EntityManagerFactory emf;

    // Constructor PRIVADO: crea la EntityManagerFactory una sola vez
    private JPAUtil() {
        // Silencia los mensajes INFO y WARN de Hibernate en la consola
        Logger.getLogger("org.hibernate").setLevel(Level.SEVERE);
        this.emf = Persistence.createEntityManagerFactory(UNIDAD_PERSISTENCIA);
    }

    // Método estático de acceso global (igual que en ConexionBD)
    public static JPAUtil getInstancia() {
        if (instancia == null) {
            instancia = new JPAUtil();
        }
        return instancia;
    }

    // Devuelve un EntityManager nuevo para ejecutar una operación
    public EntityManager getEntityManager() {
        return this.emf.createEntityManager();
    }

    // Cierre controlado al finalizar la aplicación
    public void cerrar() {
        if (this.emf != null && this.emf.isOpen()) {
            this.emf.close();
        }
    }
}
```

Así, cada vez que un repositorio necesite trabajar con la base de datos hará exactamente igual que en JDBC (`ConexionBD.getInstancia().getConexion()`):

```java
EntityManager em = JPAUtil.getInstancia().getEntityManager();
```

Con `persistence.xml` y `JPAUtil` ya tenemos todo el motor preparado. En el siguiente apartado mapearemos nuestra primera entidad y realizaremos las operaciones CRUD.

</div>
