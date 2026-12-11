<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Tambah Eksperimen</title>
    </head>
    <body>
        <h2>Tambah Eksperimen</h2>

        <% if (request.getParameter("err") != null) { %>
            <p style="color: red;">Input tidak valid! Pastikan semua kolom terisi dan akurasi berupa angka antara 0 sampai 100.</p>
        <% } %>

        <form method="post" action="EksperimenServlet">
            Nama Model: <input type="text" name="nama_model" maxlength="50" required /><br /><br />
            Algoritma: <input type="text" name="algoritma" maxlength="30" required /><br /><br />
            Akurasi (%): <input type="text" name="akurasi" required /><br /><br />
            <input type="submit" value="Simpan" />
        </form>
        <br />
        <a href="daftareksperimen.jsp">&larr; Kembali ke Daftar Eksperimen</a>
    </body>
</html>