package servlets;

import java.io.IOException;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import classes.JDBC;

@WebServlet(name = "EksperimenServlet", urlPatterns = {"/EksperimenServlet"})
public class EksperimenServlet extends HttpServlet {

    protected void processRequest(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");

        String menu = request.getParameter("m");
        String id = request.getParameter("id");
        String namaModel = request.getParameter("nama_model");
        String algoritma = request.getParameter("algoritma");
        String akurasiStr = request.getParameter("akurasi");

        double akurasi;
        try {
            if (namaModel == null || namaModel.trim().isEmpty()
                    || algoritma == null || algoritma.trim().isEmpty()
                    || akurasiStr == null || akurasiStr.trim().isEmpty()) {
                throw new IllegalArgumentException("Input kosong");
            }
            akurasi = Double.parseDouble(akurasiStr.trim());
            if (Double.isNaN(akurasi) || Double.isInfinite(akurasi) || akurasi < 0 || akurasi > 100) {
                throw new NumberFormatException("Akurasi di luar rentang 0-100");
            }
        } catch (Exception e) {
            if ("upd".equals(menu)) {
                response.sendRedirect("editeksperimen.jsp?id=" + id + "&err=1");
            } else {
                response.sendRedirect("tambaheksperimen.jsp?err=1");
            }
            return;
        }

        String safeNamaModel = namaModel.trim().replace("'", "''");
        String safeAlgoritma = algoritma.trim().replace("'", "''");

        JDBC db = new JDBC();
        if (db.isConnected) {
            if ("upd".equals(menu)) {
                db.runQuery("UPDATE eksperimen SET nama_model = '" + safeNamaModel
                        + "', algoritma = '" + safeAlgoritma
                        + "', akurasi = " + akurasi
                        + " WHERE id = '" + id + "'");
            } else {
                db.runQuery("INSERT INTO eksperimen (nama_model, algoritma, akurasi) VALUES ('"
                        + safeNamaModel + "', '" + safeAlgoritma + "', " + akurasi + ")");
            }
            db.disconnect();
        }

        response.sendRedirect("daftareksperimen.jsp");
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