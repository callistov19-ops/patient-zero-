<%@page import="classes.JDBC, java.sql.ResultSet"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Daftar Eksperimen Model</title>
    </head>
    <body>
        <h2>Daftar Eksperimen Model</h2>
        <p><a href="tambaheksperimen.jsp">Tambah Eksperimen</a></p>

        <%
            JDBC db = new JDBC();
            int totalEksperimen = 0;
            double rataRataAkurasi = 0.0;
            double akurasiTertinggi = 0.0;

            if (db.isConnected) {
                ResultSet rsStat = db.getData(
                    "SELECT COUNT(*) AS total, COALESCE(AVG(akurasi), 0) AS rata_rata, COALESCE(MAX(akurasi), 0) AS tertinggi FROM eksperimen"
                );
                if (rsStat != null && rsStat.next()) {
                    totalEksperimen = rsStat.getInt("total");
                    rataRataAkurasi = rsStat.getDouble("rata_rata");
                    akurasiTertinggi = rsStat.getDouble("tertinggi");
                }
            }
        %>

        <h3>Ringkasan Statistik</h3>
        <ul>
            <li>Jumlah Total Eksperimen: <strong><%= totalEksperimen %></strong></li>
            <li>Rata-rata Akurasi: <strong><%= String.format("%.2f", rataRataAkurasi) %>%</strong></li>
            <li>Akurasi Tertinggi: <strong><%= akurasiTertinggi %>%</strong></li>
        </ul>

        <table border="1" cellpadding="6" cellspacing="0">
            <tr>
                <th>ID</th>
                <th>Nama Model</th>
                <th>Algoritma</th>
                <th>Akurasi (%)</th>
                <th>Status</th>
                <th>Aksi</th>
            </tr>
            <%
                if (db.isConnected) {
                    ResultSet rs = db.getData("SELECT * FROM eksperimen");
                    while (rs != null && rs.next()) {
                        int id = rs.getInt("id");
                        String namaModel = rs.getString("nama_model");
                        String algoritma = rs.getString("algoritma");
                        double akurasi = rs.getDouble("akurasi");
                        String status = (akurasi >= 80) ? "Baik" : "Perlu Ditingkatkan";

                        out.print("<tr>");
                        out.print("<td>" + id + "</td>");
                        out.print("<td>" + namaModel + "</td>");
                        out.print("<td>" + algoritma + "</td>");
                        out.print("<td>" + akurasi + "</td>");
                        out.print("<td>" + status + "</td>");
                        out.print("<td><a href='editeksperimen.jsp?id=" + id + "'>Update</a></td>");
                        out.print("</tr>");
                    }
                    db.disconnect();
                } else {
                    out.print("<tr><td colspan='6'>" + db.message + "</td></tr>");
                }
            %>
        </table>
    </body>
</html>