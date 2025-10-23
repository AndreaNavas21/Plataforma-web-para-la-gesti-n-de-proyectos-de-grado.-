<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@include file="/WEB-INF/jspf/conexion.jspf" %>

<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1"/>
  <title>Sistema de Proyectos — Evaluador (Pendientes)</title>

  <!-- Bootstrap 4 -->
  <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css"/>
  <!-- Font Awesome -->
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css"/>

  <style>
    :root{
      /* Paleta institucional usada en el index.jsp */
      --uts-primary:#C3D730;  /* verde UTS (acento) */
      --uts-primary-dark:#1f2a1c;
      --uts-gray:#B3B3B3;
      --bg-soft:#F7F9FB;
      --text-dark:#212529;
    }

    html, body { height: 100%; }
    body{
      background: var(--bg-soft);
      color: var(--text-dark);
    }

    /* Topbar institucional (igual línea visual al index.jsp) */
    .topbar{
      background:#fff;
      border-bottom:4px solid var(--uts-primary);
    }
    .brand-lockup{
      display:flex; align-items:center; gap:.75rem; font-weight:700; letter-spacing:.2px;
    }
    .brand-badge{
      width:40px; height:40px; border-radius:6px; background:var(--uts-primary);
      display:flex; align-items:center; justify-content:center; color:#23310b;
    }
    .brand-title small{
      display:block; font-weight:500; color:#6c757d; letter-spacing:.3px;
    }

    .page-title{ color:var(--uts-primary-dark); }
    .badge-estado{ background: var(--uts-primary); }
    .table thead th{ background:#f7f7f7; }
    .card{ border-radius:.6rem; }

    /* Botones acordes al acento UTS */
    .btn-outline-primary{
      border-color: var(--uts-primary);
      color: var(--uts-primary-dark);
    }
    .btn-outline-primary:hover{
      background: var(--uts-primary);
      color:#1f2a1c;
    }
    .btn-primary{
      background:#1f2a1c; border:none;
    }
    .btn-primary:hover{
      background:#24301e;
    }
  </style>
</head>
<body>

<!-- Topbar (misma estética del index.jsp) -->
<header class="topbar">
  <div class="container d-flex align-items-center justify-content-between py-2">
    <div class="brand-lockup">
      <div class="brand-badge" aria-hidden="true">
        <i class="fas fa-graduation-cap"></i>
      </div>
      <div class="brand-title">
        <span>Sistema de Proyectos</span>
        <small>Evaluador — Pendientes</small>
      </div>
    </div>
    <a href="../index.jsp" class="btn btn-sm btn-light">
      <i class="fas fa-sign-out-alt"></i> Cerrar sesión
    </a>
  </div>
</header>

<div class="container my-4">

  <!-- Resolver id del evaluador desde parámetros -->
  <c:set var="idEvaluador" value="${empty param.id_evaluador ? param.id_usuario : param.id_evaluador}" />

  <!-- Traer nombre del evaluador (encabezado) -->
  <sql:query var="eva" dataSource="${db}">
    SELECT CONCAT(nombre,' ',apellido) AS evaluador
      FROM usuarios
     WHERE id_usuario = ?
    <sql:param value="${idEvaluador}"/>
  </sql:query>

  <div class="d-flex justify-content-between align-items-center mb-3">
    <h3 class="page-title mb-0">
      <i class="fas fa-clipboard-list"></i> Proyectos pendientes por revisar/aprobar
    </h3>
    <span class="text-muted">
      Evaluador: <strong><c:out value="${eva.rowCount > 0 ? eva.rows[0].evaluador : ''}"/></strong>
    </span>
  </div>

  <!-- Consulta: proyectos asignados al evaluador en estado 5 (Aprobado por Director) -->
  <sql:query var="proyectos" dataSource="${db}">
    SELECT
      p.id_proyecto,
      p.nombre_proyecto,
      p.descripcion,
      p.link_proyecto,
      ep.nombre_estado AS estado,
      CONCAT(e1.nombre,' ',e1.apellido) AS estudiante1,
      CONCAT(e2.nombre,' ',e2.apellido) AS estudiante2,
      CONCAT(d.nombre,' ',d.apellido)  AS director
    FROM proyectos p
    INNER JOIN estado_proyecto ep ON ep.id_estado = p.estado_fk
    LEFT JOIN usuarios e1 ON e1.id_usuario = p.Estudiante1_fk
    LEFT JOIN usuarios e2 ON e2.id_usuario = p.Estudiante2_fk
    LEFT JOIN usuarios d  ON d.id_usuario  = p.Director_fk
    WHERE p.estado_fk = 5
      AND p.Evaluador_fk = ?
    ORDER BY p.id_proyecto DESC
    <sql:param value="${idEvaluador}"/>
  </sql:query>

  <c:choose>
    <c:when test="${proyectos.rowCount == 0}">
      <div class="alert alert-secondary" role="alert">
        <i class="fas fa-inbox"></i> No tienes proyectos pendientes en estado 5.
      </div>
    </c:when>
    <c:otherwise>

      <div class="table-responsive">
        <table class="table table-bordered table-hover bg-white">
          <thead>
            <tr>
              <th style="width:80px">#</th>
              <th>Proyecto</th>
              <th style="width:160px">Estado</th>
              <th>Estudiante(s)</th>
              <th>Director</th>
              <th style="width:150px">Link Proyecto</th>
              <th style="width:140px">Acción</th>
            </tr>
          </thead>
          <tbody>
            <c:forEach var="p" items="${proyectos.rows}">
              <tr>
                <td><span class="badge badge-estado badge-pill text-white">#<c:out value="${p.id_proyecto}"/></span></td>
                <td>
                  <strong><c:out value="${p.nombre_proyecto}"/></strong>
                  <div class="text-muted small"><c:out value="${p.descripcion}"/></div>
                </td>
                <td><span class="badge badge-success"><c:out value="${p.estado}"/></span></td>
                <td>
                  <i class="fas fa-user-graduate"></i> <c:out value="${p.estudiante1}"/>
                  <c:if test="${not empty p.estudiante2}">
                    <br/><i class="fas fa-user-graduate"></i> <c:out value="${p.estudiante2}"/>
                  </c:if>
                </td>
                <td><c:out value="${p.director}"/></td>
                <td>
                  <c:choose>
                    <c:when test="${not empty p.link_proyecto}">
                      <a class="btn btn-sm btn-outline-primary" href="${p.link_proyecto}" target="_blank" rel="noopener">
                        <i class="fas fa-external-link-alt"></i> Abrir
                      </a>
                    </c:when>
                    <c:otherwise>
                      <span class="badge badge-secondary">Sin link</span>
                    </c:otherwise>
                  </c:choose>
                </td>
                <td>
                  <a class="btn btn-sm btn-primary"
                     href="aprobar.jsp?id_proyecto=${p.id_proyecto}&id_evaluador=${idEvaluador}">
                    <i class="fas fa-tasks"></i> Gestionar
                  </a>
                </td>
              </tr>
            </c:forEach>
          </tbody>
          <tfoot>
            <tr>
              <td colspan="7" class="text-right text-muted">
                Total: <strong><c:out value="${proyectos.rowCount}"/></strong> proyecto(s)
              </td>
            </tr>
          </tfoot>
        </table>
      </div>

    </c:otherwise>
  </c:choose>
</div>

</body>
</html>
