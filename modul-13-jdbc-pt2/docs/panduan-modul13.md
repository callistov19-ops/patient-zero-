# Panduan Praktikum Modul 13: JDBC Part 2 (Update & Delete Data)

Dokumen ini merupakan lanjutan dari panduan praktikum sebelumnya (**Modul 12**: `Create` dan `Read`). Pada **Modul 13**, kita akan melengkapi siklus CRUD (*Create, Read, Update, Delete*) pada aplikasi web berbasis **JSP, Servlet, dan JDBC** dengan menambahkan fitur pengubahan (`UPDATE`) dan penghapusan (`DELETE`) data dari database.

**Target Hasil Akhir Praktikum:**
1. Servlet `servlets.BarangServlet` mampu menangani tiga aksi sekaligus (`INSERT`, `UPDATE`, dan `DELETE`) menggunakan parameter URL `m`.
2. Halaman `editbarang.jsp` berhasil mengambil data lama berdasarkan `id_barang` yang dipilih, menampilkannya di dalam form, lalu mengirimkan perubahannya ke `BarangServlet`.
3. Halaman `daftarbarang.jsp` memiliki kolom **Aksi** berisi tautan **Update** dan **Delete** untuk setiap baris data barang.

---

## Persiapan Proyek (Menyalin Proyek Modul 12)

Jika kamu ingin memisahkan proyek **Modul 13** dari **Modul 12** tanpa membuat konfigurasi dari awal:

1. Salin (*copy-paste*) folder utama proyek `modul12` menjadi folder baru bernama `modul13`.
2. Buka file `pom.xml` di dalam proyek `modul13`, lalu ubah tag `<artifactId>` dan `<name>` menjadi `modul13` agar URL aplikasi di server Tomcat berubah menjadi `http://localhost:8080/modul13` dan tidak bentrok dengan proyek sebelumnya.
3. Klik kanan proyek `modul13` di NetBeans $\rightarrow$ pilih **Clean and Build**.

### Struktur Proyek Acuan

```text
modul13
├── Web Pages
│   ├── daftarbarang.jsp       <-- Dimodifikasi (13.2.C)
│   ├── editbarang.jsp         <-- Baru (13.2.B)
│   ├── index.html
│   ├── index.jsp
│   ├── jdbc.jsp
│   └── tambahbarang.jsp
└── Source Packages
    ├── classes
    │   └── JDBC.java
    └── servlets
        ├── BarangServlet.java <-- Dimodifikasi (13.2.A)
        └── PrakServlet.java
```

> **Catatan Konsistensi Kolom Database:** Pada pembuatan tabel `barang` di bagian **12.2.B**, kolom *primary key* bernama `id_barang`. Pada contoh modul PDF sering tertulis `id`. Pastikan seluruh query SQL (`WHERE id_barang = ...`) dan pemanggilan `rs.getInt("id_barang")` menggunakan nama kolom `id_barang` sesuai tabel di MariaDB kamu.

---

## 13.1 Pendahuluan

Setelah berhasil mengimplementasikan operasi **Create** (`INSERT` lewat `tambahbarang.jsp`) dan **Read** (`SELECT` lewat `daftarbarang.jsp`), tahap berikutnya adalah melengkapi fitur manipulasi data:

* **Update (`UPDATE`):** Mengambil data satu baris berdasarkan ID ke dalam form edit, lalu menyimpan perubahan nama barang ke database.
* **Delete (`DELETE`):** Menghapus baris data tertentu dari database berdasarkan ID yang dipilih pada tabel.

Alur kerja **Update** dan **Delete** pada arsitektur MVC sederhana ini adalah:

$$
\text{daftarbarang.jsp} \xrightarrow{\text{Klik Update}} \text{editbarang.jsp (Form)} \xrightarrow{\text{POST ?m=upd}} \text{BarangServlet} \xrightarrow{\text{sendRedirect}} \text{daftarbarang.jsp}
$$

$$
\text{daftarbarang.jsp} \xrightarrow{\text{Klik Delete (?m=del)}} \text{BarangServlet} \xrightarrow{\text{sendRedirect}} \text{daftarbarang.jsp}
$$

---

## 13.2 Update dan Delete Data

### A. Memodifikasi `BarangServlet.java`

Agar tidak perlu membuat banyak file Servlet untuk setiap aksi (`tambah`, `ubah`, `hapus`), kita memanfaatkan parameter query string `m` (*mode* / *menu*) pada URL `BarangServlet`:
* `m=upd` $\rightarrow$ menjalankan query `UPDATE`
* `m=del` $\rightarrow$ menjalankan query `DELETE`
* Selain itu (tanpa parameter `m`) $\rightarrow$ menjalankan query `INSERT`

Buka file `BarangServlet.java` di dalam package `servlets`, lalu sesuaikan method `processRequest` menjadi seperti berikut:

```java
package servlets;

import classes.JDBC;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet(name = "BarangServlet", urlPatterns = {"/BarangServlet"})
public class BarangServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");

        JDBC db = new JDBC();
        if (db.isConnected) {
            // Membaca parameter 'm' dari URL untuk menentukan jenis aksi CRUD
            String menu = request.getParameter("m");

            if ("upd".equals(menu)) {
                String id = request.getParameter("id");
                String nama = request.getParameter("nama");
                db.runQuery("update barang set nama = '" + nama + "' where id_barang = '" + id + "'");
            } else if ("del".equals(menu)) {
                String id = request.getParameter("id");
                db.runQuery("delete from barang where id_barang = '" + id + "'");
            } else {
                String nama = request.getParameter("nama");
                db.runQuery("insert into barang (nama) values ('" + nama + "')");
            }

            db.disconnect();
        }

        // Kembali ke halaman utama daftar barang setelah proses selesai
        response.sendRedirect("daftarbarang.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        processRequest(request, response);
    }
}
```

> **Mengapa menulis `"upd".equals(menu)` dan bukan `menu.equals("upd")`?**
> Saat form `tambahbarang.jsp` dikirimkan, URL tujuannya hanya `BarangServlet` tanpa parameter `?m=...`, sehingga nilai `menu` adalah `null`. Jika kita menulis `menu.equals("upd")`, Java akan melempar `NullPointerException`. Menempatkan literal string di depan (`"upd".equals(menu)`) aman dari `null` dan langsung mengembalikan `false`.

### B. Membuat Halaman Form `editbarang.jsp`

Halaman `editbarang.jsp` menerima parameter `id` dari URL (contoh: `editbarang.jsp?id=1`), mengambil data lama dari database agar pengguna bisa melihat nama barang sebelumnya di dalam kotak input, lalu mengirimkan perubahan tersebut ke `BarangServlet?m=upd&id=...`.

1. Klik kanan folder **Web Pages** $\rightarrow$ **New** $\rightarrow$ **JSP** $\rightarrow$ beri nama `editbarang` (gunakan huruf kecil semua agar konsisten dengan tautan di `daftarbarang.jsp`).
2. Ganti seluruh isi file `editbarang.jsp` dengan kode berikut:

```jsp
<%@page import="classes.JDBC, java.sql.ResultSet"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Edit Barang</title>
    </head>
    <body>
        <h2>Form Edit Barang</h2>
        <%
            String id = "";
            String nama = "";
            JDBC db = new JDBC();

            if (db.isConnected) {
                id = request.getParameter("id");
                ResultSet rs = db.getData("select * from barang where id_barang = '" + id + "'");
                if (rs != null && rs.next()) {
                    nama = rs.getString("nama");
                }
                db.disconnect();
            } else {
                out.print("<p>" + db.message + "</p>");
            }
        %>

        <!-- Pastikan tidak ada spasi ekstra setelah 'id=' pada atribut action -->
        <form method="post" action="BarangServlet?m=upd&id=<%=id%>">
            Nama Barang: <input type="text" name="nama" value="<%=nama%>" maxlength="20" required /><br /><br />
            <input type="submit" value="Edit" />
        </form>
        <br />
        <a href="daftarbarang.jsp">&larr; Kembali ke Daftar Barang</a>
    </body>
</html>
```

### C. Memodifikasi `daftarbarang.jsp` (Menambahkan Tombol Update & Delete)

Langkah terakhir adalah menambahkan kolom **Aksi** pada tabel di `daftarbarang.jsp` yang memuat tautan **Delete** dan **Update** dengan menyisipkan ID masing-masing baris data.

Buka file `daftarbarang.jsp` dan perbarui isinya menjadi seperti berikut:

```jsp
<%@page import="classes.JDBC, java.sql.ResultSet"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Daftar Barang</title>
    </head>
    <body>
        <h2>Daftar Barang</h2>
        <p><a href="tambahbarang.jsp">+ Tambah Barang Baru</a></p>

        <table border="1" cellpadding="6" cellspacing="0">
            <tr>
                <th>ID</th>
                <th>Nama</th>
                <th>Aksi</th>
            </tr>
            <%
                JDBC db = new JDBC();
                if (db.isConnected) {
                    ResultSet rs = db.getData("select * from barang");
                    while (rs != null && rs.next()) {
                        int idBarang = rs.getInt("id_barang");
                        out.print("<tr>");
                        out.print("<td>" + idBarang + "</td>");
                        out.print("<td>" + rs.getString("nama") + "</td>");
                        out.print("<td>"
                                + "<a href='BarangServlet?m=del&id=" + idBarang + "' onclick=\"return confirm('Yakin ingin menghapus data ini?')\">Delete</a>"
                                + " &nbsp;|&nbsp; "
                                + "<a href='editbarang.jsp?id=" + idBarang + "'>Update</a>"
                                + "</td>");
                        out.print("</tr>");
                    }
                    db.disconnect();
                } else {
                    out.print("<tr><td colspan='3'>" + db.message + "</td></tr>");
                }
            %>
        </table>
    </body>
</html>
```

**Checkpoint 13.2 (Pengujian CRUD Lengkap):**
1. Jalankan proyek (**Run**) atau buka `http://localhost:8080/modul13/daftarbarang.jsp`.
2. **Uji Create:** Klik **+ Tambah Barang Baru**, masukkan nama barang (misalnya `Mouse`), lalu simpan. Pastikan muncul di tabel.
3. **Uji Update:** Klik tautan **Update** pada baris `Mouse`. Pastikan kotak input pada `editbarang.jsp` otomatis terisi teks `Mouse`. Ubah menjadi `Mouse Wireless`, klik **Edit**, dan pastikan nama barang pada tabel ikut berubah.
4. **Uji Delete:** Klik tautan **Delete** pada salah satu baris, konfirmasi dialog, dan pastikan baris tersebut terhapus dari tabel maupun database.

---

## Panduan Mengulang di Rumah & Troubleshooting

### Tabel Troubleshooting Umum (Modul 13)

| Gejala / Pesan Error | Penyebab Umum | Solusi |
| :--- | :--- | :--- |
| **`Unknown column 'id' in 'where clause'`** | Query SQL di `BarangServlet` atau `editbarang.jsp` memakai `where id = ...`, padahal nama kolom di tabel `barang` adalah `id_barang`. | Ganti seluruh `id` pada klausa `WHERE` dan `rs.getInt(...)` menjadi `id_barang`. |
| **HTTP Status 404 – `/modul13/editBarang.jsp`** | Perbedaan huruf besar/kecil (*case-sensitive*) antara nama file (`editbarang.jsp`) dengan tautan `href` (`editBarang.jsp`). | Samakan penulisan huruf kecil semua (`editbarang.jsp`) pada nama file maupun atribut `href`. |
| **Data tidak berubah saat klik tombol Edit** | Terdapat spasi di antara `id=` dan `<%=id%>` pada `action="BarangServlet?m=upd&id= <%=id%>"` sehingga parameter yang terbaca memiliki spasi atau tidak cocok. | Pastikan tidak ada spasi: `action="BarangServlet?m=upd&id=<%=id%>"`. |
| **`NullPointerException` saat menambah barang baru** | Mengecek kondisi mode dengan `menu.equals("upd")` saat `menu` bernilai `null`. | Gunakan `"upd".equals(menu)` agar aman ketika parameter `m` tidak dikirimkan. |