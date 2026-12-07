 # Panduan Praktikum: JSP, Tomcat Server, Java Servlet, dan JDBC

Dokumen ini disusun sebagai pegangan langkah demi langkah bagi praktikan saat mengikuti sesi praktikum di kelas maupun saat mengulang latihan secara mandiri di rumah.

## Persiapan Lingkungan (Kelas & Rumah)

Sebelum masuk ke langkah kode, pastikan lingkungan database dan server sudah siap.

### A. Instalasi XAMPP (MySQL & phpMyAdmin)

1. Unduh dan jalankan installer XAMPP:
   `http://downloads.sourceforge.net/project/xampp/XAMPP%20Windows/8.3.37/xampp-windows-x64-8.3.37-0-VC16-installer.exe`
2. Pada tahap pemilihan komponen (*Select Components*), cukup centang **MySQL** dan **phpMyAdmin** (komponen lain seperti Apache tidak wajib dicentang karena server web Java sudah menggunakan Tomcat).
3. Buka **XAMPP Control Panel**, lalu klik **Start** pada baris **MySQL**.

### B. Mengatur Password User `root` pada MySQL/MariaDB

Secara bawaan, user `root` pada XAMPP tidak memiliki password. Untuk keamanan dan kesesuaian konfigurasi driver modern, atur password untuk `root`:

1. Klik tombol **Shell** di XAMPP Control Panel.
2. Masuk ke konsol database dengan mengetik:
   ```sql
   mysql -u root
   ```
3. Jalankan perintah SQL berikut untuk mengatur password baru (ganti `password_baru_kamu` dengan password pilihanmu dan catat baik-baik):
   ```sql
   ALTER USER 'root'@'localhost' IDENTIFIED BY 'password_baru_kamu';
   FLUSH PRIVILEGES;
   EXIT;
   ```

> **Catatan Penting:** Pada contoh modul lama sering tertulis password kosong `""`. Karena kamu sudah mengatur password baru, gunakan password tersebut pada kode koneksi Java nanti.

## 11.4 Java Server Page (JSP)

### 11.4.1 Pengenalan JSP

**Java Server Page (JSP)** adalah halaman web berbasis HTML yang memungkinkan penyisipan kode Java (melalui tag seperti `<% ... %>` dan `<%@page ... %>`) untuk menghasilkan tampilan yang dinamis dari sisi server.

**Target Hasil Akhir Praktikum:**
1. Proyek Maven Web Application berjalan di atas Apache Tomcat 9.
2. Halaman `index.jsp` dapat mengirim data form ke Servlet dan menampilkan kembali hasil olahannya.
3. Database `test` dan tabel `barang` terbuat di MariaDB/MySQL.
4. Kelas `classes.JDBC` berhasil membuka koneksi, menjalankan perintah `INSERT`, dan menutup koneksi saat dipanggil dari halaman `jdbc.jsp`.

### 11.4.2 Tomcat Server

**Apache Tomcat** berperan sebagai *web container* / server lokal yang mengeksekusi file JSP dan kelas Servlet agar dapat diakses melalui browser.

1. Unduh paket ZIP **Apache Tomcat 9** dari tautan resmi:
   `https://dlcdn.apache.org/tomcat/tomcat-9/v9.0.124/bin/apache-tomcat-9.0.124.zip`
2. Ekstrak file ZIP tersebut ke direktori kerja praktikum sehingga path foldernya berada di:
   ```text
   .\modul-12-java-servlet-dan-jdbc-pt1\tools\apache-tomcat-9.0.124
   ```
3. Daftarkan server Tomcat 9 tersebut di IDE (NetBeans: tab **Services** $\rightarrow$ klik kanan **Servers** $\rightarrow$ **Add Server** $\rightarrow$ pilih **Apache Tomcat or TomEE**, lalu arahkan **Server Location** ke `.\modul-12-java-servlet-dan-jdbc-pt1\tools\apache-tomcat-9.0.124`).

Setelah server Tomcat terdaftar di IDE, kita siap membuat proyek aplikasi web dan file JSP pertama pada tahap **12.1** di bawah ini.

## 12.1 Java Servlet

**Java Servlet** adalah kelas Java di sisi server (turunan dari `HttpServlet`) yang bertugas menerima permintaan (*request*) HTTP dari pengguna, memproses logika atau data, dan meneruskan hasilnya kembali ke halaman tampilan (JSP).

### A. Membuat Proyek Maven Web Application

Pada proyek berbasis **Apache Maven**, struktur folder dan library eksternal dikelola secara otomatis melalui satu file konfigurasi utama bernama `pom.xml` (*Project Object Model*).

1. Buat proyek baru: **File** $\rightarrow$ **New Project** $\rightarrow$ kategori **Java with Maven** $\rightarrow$ pilih **Web Application**.
2. Beri nama proyek (misalnya `modul12`).
3. Pada pilihan server dan versi Java EE, pilih **Apache Tomcat** dan **Java EE 7 Web** (menggunakan paket standar `javax.servlet`).

### B. Menyesuaikan `pom.xml` untuk Kompilasi Java 17

Template proyek Maven bawaan sering kali mencantumkan versi *plugin* lama yang dapat bentrok jika sistem komputermu menggunakan JDK versi terbaru (seperti Java 21 atau Java 27). Buka file `pom.xml` di bagian **Project Files**, lalu cari tag `<properties>` dan `<build>` di dalam tag utama `<project>...</project>`. Sesuaikan isinya menjadi seperti berikut (timpa bagian `<properties>` dan `<build>` lama jika sudah ada):

```xml
<properties>
    <endorsed.dir>${project.build.directory}/endorsed</endorsed.dir>
    <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
    <!-- Mengatur target kompilasi kode sumber Java ke versi 17 -->
    <maven.compiler.source>17</maven.compiler.source>
    <maven.compiler.target>17</maven.compiler.target>
</properties>

<build>
    <plugins>
        <!-- Plugin untuk mengompilasi file .java menjadi bytecode -->
        <plugin>
            <groupId>org.apache.maven.plugins</groupId>
            <artifactId>maven-compiler-plugin</artifactId>
            <version>3.13.0</version>
            <configuration>
                <source>17</source>
                <target>17</target>
            </configuration>
        </plugin>

        <!-- Plugin untuk membungkus aplikasi web menjadi file .war -->
        <plugin>
            <groupId>org.apache.maven.plugins</groupId>
            <artifactId>maven-war-plugin</artifactId>
            <version>3.4.0</version>
        </plugin>
    </plugins>
</build>
```

### C. Membuat Halaman Form (`index.jsp`)

Halaman `index.jsp` berada di dalam folder **Web Pages**. Halaman ini menyediakan form HTML untuk mengirimkan data ke Servlet, sekaligus menampilkan data hasil olahan yang dikirim balik oleh Servlet melalui objek `request`.

```jsp
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Form Input Mahasiswa</title>
    </head>
    <body>
        <h2>Form Data Mahasiswa</h2>
        <!-- Atribut action mengarah ke URL mapping Servlet -->
        <form action="PrakServlet" method="POST">
            NIM: <input type="text" name="nim" required /><br /><br />
            Nama: <input type="text" name="nama" required /><br /><br />
            <input type="submit" value="Kirim" />
        </form>

        <hr />
        <%
            // Mengambil atribut yang dikirim balik oleh Servlet (jika sudah disubmit)
            Object nim = request.getAttribute("nim");
            Object nama = request.getAttribute("nama");

            if (nim != null && nama != null) {
                out.print("<p>" + nim + "</p>");
                out.print("<p>" + nama + "</p>");
            }
        %>
    </body>
</html>
```

### D. Membuat Servlet (`PrakServlet.java`)

Dalam paradigma OOP di Java, Servlet adalah sebuah *class* turunan `HttpServlet` yang bertugas menangani lalu lintas HTTP. Buat Servlet baru di dalam package `servlets` (klik kanan **Source Packages** $\rightarrow$ **New** $\rightarrow$ **Servlet** $\rightarrow$ beri nama `PrakServlet` dan package `servlets`).

Saat file `PrakServlet.java` otomatis dibuatkan oleh NetBeans, kamu akan melihat kerangka *class* beserta method `processRequest`, `doGet`, dan `doPost`. Jangan hapus deklarasi *class* maupun method bawaannya—cukup sesuaikan isi method `processRequest` di dalam `PrakServlet.java` menjadi seperti berikut:

1. Membaca nilai input form lewat `request.getParameter(...)`.
2. Mengolah string hasil pembacaan.
3. Menyimpan data hasil olahan ke dalam objek `request` menggunakan `request.setAttribute(...)`.
4. Meneruskan (*forward*) objek `request` dan `response` kembali ke `index.jsp`.

```java
// Ganti/sesuaikan hanya method processRequest di dalam class PrakServlet.java
protected void processRequest(HttpServletRequest request, HttpServletResponse response)
        throws ServletException, IOException {
    // Menentukan tipe konten respons ke browser berupa HTML dengan encoding UTF-8
    response.setContentType("text/html;charset=UTF-8");

    // Mengambil data yang dikirim dari input form berdasarkan atribut 'name'
    String nim = request.getParameter("nim");
    String nama = request.getParameter("nama");

    // Memformat teks sebelum dikirim kembali ke tampilan
    nim = "NIM Anda adalah: " + nim;
    nama = "Nama Anda adalah: " + nama;

    // Menyimpan data ke dalam scope request agar bisa dibaca oleh index.jsp
    request.setAttribute("nim", nim);
    request.setAttribute("nama", nama);

    // Meneruskan (forward) request beserta atributnya ke halaman index.jsp
    request.getRequestDispatcher("index.jsp").forward(request, response);
}
```

**Checkpoint 12.1:** Jalankan proyek (**Run**), isi NIM dan Nama pada form di browser, lalu klik **Kirim**. Teks *"NIM Anda adalah: ..."* dan *"Nama Anda adalah: ..."* harus tampil di bawah garis pemisah.

## 12.2 Memulai JDBC

**JDBC (*Java Database Connectivity*)** adalah API standar pada Java untuk membuka koneksi, mengirimkan query SQL, dan memproses hasilnya dari database relasional seperti MySQL/MariaDB.

### A. Menambahkan Dependency Driver di `pom.xml`

Pada proyek Maven, penambahan pustaka dilakukan di dalam tag `<dependencies>` pada `pom.xml` (bukan melalui menu *Add Library* seperti proyek Ant). Buka kembali `pom.xml`, cari blok `<dependencies>...</dependencies>` (sejajar dengan `<properties>` dan `<build>` di dalam `<project>`), lalu tambahkan dependensi driver berikut di dalamnya:

```xml
<dependencies>
    <!-- Driver resmi JDBC untuk menghubungkan Java dengan MySQL / MariaDB -->
    <dependency>
        <groupId>com.mysql</groupId>
        <artifactId>mysql-connector-j</artifactId>
        <version>8.3.0</version>
    </dependency>
</dependencies>
```

Setelah menyimpan `pom.xml`:
1. Klik kanan nama proyek $\rightarrow$ pilih **Build** (atau **Clean and Build**).
2. Buka folder **Dependencies** pada panel proyek dan pastikan file `mysql-connector-j-8.3.0.jar` sudah muncul di dalamnya.

### B. Membuat Database `test` dan Tabel `barang`

Buka **phpMyAdmin** (`http://localhost/phpmyadmin`) atau **XAMPP Shell**, lalu jalankan perintah SQL berikut untuk membuat database `test` dan tabel `barang`:

```sql
CREATE DATABASE IF NOT EXISTS test;
USE test;

CREATE TABLE barang (
    id_barang INT(5) NOT NULL AUTO_INCREMENT,
    nama VARCHAR(20) NOT NULL,
    PRIMARY KEY (id_barang)
);
```

* `AUTO_INCREMENT` membuat nilai `id_barang` terisi otomatis secara berurutan setiap kali ada data baru masuk.
* Pastikan penulisan tipe data string adalah `VARCHAR(20)` (bukan `varchart`).

### C. Membuat Package `classes` dan Kelas `JDBC.java`

Pada tahap ini, kita menerapkan konsep **enkapsulasi dasar OOP**: seluruh urusan membuka koneksi, menjalankan perintah SQL, dan menutup koneksi dibungkus ke dalam satu *class* tersendiri bernama `JDBC`.

1. Klik kanan **Source Packages** $\rightarrow$ **New** $\rightarrow$ **Java Package** $\rightarrow$ beri nama `classes`. *(Hindari meletakkan file `.java` di default package tanpa nama agar bisa di-import oleh halaman JSP).*
2. Klik kanan package `classes` $\rightarrow$ **New** $\rightarrow$ **Java Class** $\rightarrow$ beri nama `JDBC`.

Salin kode lengkap berikut ke dalam `JDBC.java` dan ganti `PASSWORD_ROOT_KAMU` dengan password `root` MariaDB yang sudah kamu buat:

```java
package classes;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;

public class JDBC {

    // Atribut (field) untuk menyimpan state koneksi dan status pesan
    Connection con;
    Statement stmt;
    public boolean isConnected;
    public String message;

    // Konstruktor: otomatis dijalankan saat objek 'new JDBC()' dibuat
    public JDBC() {
        try {
            // Memuat kelas driver MySQL/MariaDB versi modern (Connector/J 8.x)
            Class.forName("com.mysql.cj.jdbc.Driver");

            // Alamat koneksi menuju database 'test' di server lokal port 3306
            String url = "jdbc:mysql://localhost:3306/test?useSSL=false&serverTimezone=Asia/Jakarta";

            // Membuka koneksi menggunakan username 'root' dan password yang telah diatur
            con = DriverManager.getConnection(url, "root", "PASSWORD_ROOT_KAMU");

            // Menyiapkan objek Statement untuk mengeksekusi perintah SQL
            stmt = con.createStatement();

            isConnected = true;
            message = "DB connected";
        } catch (Exception e) {
            // Blok catch menangkap error jika koneksi gagal agar aplikasi tidak crash
            isConnected = false;
            message = e.getMessage();
        }
    }

    // Method untuk menjalankan query perubahan data (INSERT, UPDATE, DELETE)
    public void runQuery(String query) {
        try {
            if (stmt == null) {
                message = "Statement belum siap (koneksi gagal)";
                return;
            }
            // executeUpdate mengembalikan jumlah baris yang terpengaruh oleh query
            int result = stmt.executeUpdate(query);
            message = "info: " + result + " rows affected";
        } catch (Exception e) {
            message = e.getMessage();
        }
    }

    // Method untuk menutup Statement dan Connection setelah selesai digunakan
    public void disconnect() {
        try {
            // Pengecekan null mencegah NullPointerException jika koneksi sejak awal gagal
            if (stmt != null) {
                stmt.close();
            }
            if (con != null) {
                con.close();
            }
            message = "DB disconnected";
        } catch (Exception e) {
            message = e.getMessage();
        }
    }
}
```

### D. Membuat Halaman Uji `jdbc.jsp`

Halaman `jdbc.jsp` dibuat terpisah dari `index.jsp` sebagai halaman pengujian khusus untuk memeriksa koneksi database dan menjalankan query `INSERT`.

1. Klik kanan folder **Web Pages** $\rightarrow$ **New** $\rightarrow$ **JSP** $\rightarrow$ beri nama `jdbc`.
2. Tuliskan kode berikut:

```jsp
<%-- Directive import agar kelas JDBC dari package 'classes' dapat dikenali di JSP --%>
<%@page import="classes.JDBC"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Uji Query JDBC</title>
    </head>
    <body>
        <%
            // Instansiasi objek db (otomatis memanggil konstruktor JDBC untuk koneksi)
            JDBC db = new JDBC();
            out.print(db.message + "<br />");

            // Pastikan query dan disconnect hanya dijalankan jika koneksi berhasil
            if (db.isConnected) {
                db.runQuery("insert into barang (nama) values ('PC')");
                out.print(db.message + "<br />");

                db.disconnect();
                out.print(db.message + "<br />");
            }
        %>
    </body>
</html>
```

**Checkpoint 12.2:**
1. Klik kanan file `jdbc.jsp` $\rightarrow$ pilih **Run File** (atau akses `http://localhost:8080/modul12/jdbc.jsp`).
2. Browser harus menampilkan tiga baris status secara berurutan:
   ```text
   DB connected
   info: 1 rows affected
   DB disconnected
   ```
3. Periksa tabel `barang` di phpMyAdmin atau jalankan `SELECT * FROM test.barang;` di XAMPP Shell. Pastikan satu baris baru berisi `nama = 'PC'` telah masuk dengan `id_barang` terisi otomatis.

## Panduan Mengulang di Rumah & Troubleshooting

### Tips Saat Mencoba Ulang di Rumah

* **Data `PC` bertambah setiap kali refresh:** Setiap kali halaman `jdbc.jsp` di-refresh, kode `INSERT` di dalamnya akan dieksekusi ulang sehingga baris `'PC'` bertambah. Jika ingin mengosongkan tabel dan mereset nomor `AUTO_INCREMENT` kembali ke `1`, jalankan perintah berikut di SQL:
  ```sql
  TRUNCATE TABLE test.barang;
  ```
* **Jangan unggah password asli ke repositori publik:** Jika menyimpan proyek ke GitHub, ganti nilai password di `JDBC.java` menjadi placeholder sebelum melakukan *commit*.

### Tabel Troubleshooting Umum

| Gejala / Pesan Error | Penyebab Umum | Solusi |
| :--- | :--- | :--- |
| **`ClassNotFoundException: com.mysql.jdbc.Driver`** | Menggunakan nama kelas driver versi lama (Connector/J 5.x) atau dependency belum terunduh. | Gunakan `com.mysql.cj.jdbc.Driver` dan lakukan **Clean and Build** pada proyek Maven. |
| **`Access denied for user 'root'@'localhost'`** | Password di `JDBC.java` masih kosong (`""`) atau tidak sama dengan password yang diatur di MariaDB. | Samakan parameter password di `DriverManager.getConnection(...)` dengan password `root` milikmu. |
| **`Communications link failure`** | Layanan MySQL di XAMPP belum dijalankan atau port bukan `3306`. | Buka XAMPP Control Panel dan pastikan modul **MySQL** berstatus **Running** (hijau). |
| **`Unknown database 'test'`** | Database `test` belum dibuat di MariaDB. | Jalankan `CREATE DATABASE IF NOT EXISTS test;` di phpMyAdmin atau XAMPP Shell. |
| **Error kompilasi versi Java / plugin Maven** | Versi JDK sistem lebih baru daripada target default plugin Maven lama. | Pastikan `<maven.compiler.source>17</maven.compiler.source>`, `<maven.compiler.target>17</maven.compiler.target>`, dan `maven-war-plugin` versi `3.4.0` sudah terpasang di `pom.xml`. |
| **Tidak menemukan menu *Add Library*** | Proyek menggunakan tipe **Maven Web Application** (bukan Ant). | Tambahkan pustaka di dalam tag `<dependencies>` pada file `pom.xml`, lalu lakukan **Build**. |