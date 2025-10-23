<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@include file="/WEB-INF/jspf/conexion.jspf" %>

<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1"/>
  <title>Buscar proyecto — Estudiante</title>

  <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css"/>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css"/>

  <style>
    :root{ --uts-primary:#C3D730; --uts-gray:#B3B3B3; --text-dark:#212529; --bg-soft:#F7F9FB; }
    body{ background:var(--bg-soft); color:var(--text-dark); }
    .topbar{ background:#fff; border-bottom:4px solid var(--uts-primary); }
    .brand-lockup{ display:flex; align-items:center; gap:.75rem; font-weight:700; }
    .brand-badge{ width:40px;height:40px;border-radius:6px;background:var(--uts-primary);display:flex;align-items:center;justify-content:center;color:#23310b; }
    .panel{ background:#fff; border:1px solid #e9ecef; border-radius:.75rem; box-shadow:0 8px 24px rgba(0,0,0,.06); }
    .panel-head{ padding:1.25rem 1.5rem; border-bottom:1px solid #eef0f2; background-image: linear-gradient(180deg,#fff,#fbfcfd); }
    .panel-accent{ height:4px; background:var(--uts-primary); }
    .panel-body{ padding:1.25rem; }
    .btn-primary-uts{ background:#1f2a1c; color:#fff; font-weight:700; border:none; border-radius:.5rem; padding:.5rem .9rem; }
    .btn-primary-uts:hover{ background:#27341f; color:#fff; }
    .table thead th{ background:#f5f7fa; }
  </style>
</head>
<body>

<header class="topbar">
  <div class="container d-flex align-items-center justify-content-between py-2">
    <div class="brand-lockup">
      <div class="brand-badge"><i class="fas fa-graduation-cap"></i></div>
      <div>
        <div>Sistema de Proyectos</div>
        <small class="text-muted">Rol: Estudiante</small>
      </div>
    </div>
    <a class="btn btn-sm btn-outline-secondary" href="../index.jsp">
      <i class="fas fa-sign-out-alt mr-1"></i> Cerrar sesión
    </a>
  </div>
</header>

<main class="container my-4">
  <section class="panel">
    <div class="panel-head">
      <h1 class="h4 mb-0">Buscar y elegir proyecto</h1>
      <small class="text-muted">Diligencia tus datos, ingresa el link de pago, selecciona un proyecto disponible y envía tu solicitud.</small>
    </div>
    <div class="panel-accent"></div>
    <div class="panel-body">

      <!-- ===================== PARÁMETROS ===================== -->
      <c:set var="idUsuarioDesdeIndex" value="${param.id_usuario}" />
      <c:set var="idEst1"       value="${empty param.id_est1 ? idUsuarioDesdeIndex : param.id_est1}" />
      <c:set var="idEst2"       value="${param.id_est2}" />
      <c:set var="idProyectoSel" value="${param.id_proyecto_sel}" />
      <c:set var="linkPago"     value="${param.link_pago}" />
      <c:set var="accion"       value="${param.accion}" />
      <c:set var="yaTieneProyecto" value="false" />

      <!-- ===================== VERIFICACIONES ===================== -->

      <c:if test="${not empty idEst1}">
        <sql:query var="qTiene" dataSource="${db}">
          SELECT COUNT(*) AS total
          FROM proyectos
          WHERE Estudiante1_fk = ? OR Estudiante2_fk = ?
          <sql:param value="${idEst1}" />
          <sql:param value="${idEst1}" />
        </sql:query>
        <c:set var="yaTieneProyecto" value="${qTiene.rows[0].total > 0}" />
      </c:if>

      <sql:query var="qDisponibles" dataSource="${db}">
        SELECT id_proyecto, nombre_proyecto, descripcion
        FROM proyectos
        WHERE estado_fk = 1
        ORDER BY nombre_proyecto
      </sql:query>

      <!-- ===================== ACCIÓN: ENVIAR ===================== -->
      <c:if test="${accion == 'enviar'}">
        <!-- Validación mínima del lado servidor sin JS -->
        <c:choose>
          <c:when test="${empty idEst1 or empty idProyectoSel or empty linkPago}">
            <div class="alert alert-danger mb-3">
              <i class="fas fa-exclamation-circle mr-1"></i>
              Debes ingresar el <strong>ID Estudiante 1</strong>, elegir un <strong>proyecto</strong> y diligenciar el <strong>link de pago</strong>.
            </div>
          </c:when>
          <c:when test="${yaTieneProyecto}">
            <div class="alert alert-warning mb-3">
              <i class="fas fa-exclamation-triangle mr-1"></i>
              Ya registraste una solicitud y tienes un proyecto asociado. No puedes enviar otra.
            </div>
          </c:when>
          <c:otherwise>
            <!-- Intento de asignación + guardado del link de pago en columna 'link' -->
            <sql:update var="updProyecto" dataSource="${db}">
              UPDATE proyectos
              SET Estudiante1_fk = ?,
                  Estudiante2_fk = ?,
                  estado_fk       = 2,
                  link_pago       = ?
              WHERE id_proyecto  = ?
                AND estado_fk    = 1
                AND Estudiante1_fk IS NULL
              <sql:param value="${idEst1}" />
              <sql:param value="${empty idEst2 ? null : idEst2}" />
              <sql:param value="${linkPago}" />
              <sql:param value="${idProyectoSel}" />
            </sql:update>

            <c:choose>
              <c:when test="${updProyecto > 0}">
            <div class="alert alert-success mb-3">
              <i class="fas fa-check-circle mr-1"></i>
              ¡Solicitud enviada con éxito! El proyecto quedó en <strong>Elegido por Estudiante</strong> y se registró tu link de pago.
            </div>

                <sql:query var="qResumen" dataSource="${db}">
                  SELECT p.id_proyecto, p.nombre_proyecto, p.descripcion, p.estado_fk, p.link_pago
                  FROM proyectos p
                  WHERE p.id_proyecto = ?
                  <sql:param value="${idProyectoSel}" />
                </sql:query>

                <c:forEach var="r" items="${qResumen.rows}">
                  <div class="card mb-3">
                    <div class="card-body">
                      <h5 class="card-title mb-1">${r.nombre_proyecto}</h5>
                      <p class="mb-2 text-muted">${r.descripcion}</p>
                      <p class="mb-2">
                        <strong>Link de pago:</strong> 
                        <a href="${r.link_pago}" target="_blank" rel="noopener">${r.link_pago}</a></p>
                      <span class="badge badge-success">Elegido por Estudiante (id_estado = 2)</span>
                    </div>
                  </div>
                </c:forEach>

                <c:set var="bloquearForm" value="true" />
              </c:when>
              <c:otherwise>
                <div class="alert alert-danger mb-3">
                  <i class="fas fa-times-circle mr-1"></i>
                  No se pudo asignar el proyecto. Es posible que ya no esté disponible.
                </div>
              </c:otherwise>
            </c:choose>
          </c:otherwise>
        </c:choose>
      </c:if>

      <!-- Si ya tiene proyecto y no se acaba de asignar, bloqueamos -->
      <c:if test="${empty bloquearForm and yaTieneProyecto}">
        <div class="alert alert-info mb-0">
          <i class="fas fa-info-circle mr-1"></i>
          Ya tienes un proyecto asociado. No es posible registrar una nueva solicitud.
        </div>
      </c:if>

      <!-- ===================== FORMULARIO ===================== -->
      <c:if test="${empty bloquearForm and not yaTieneProyecto}">
        <form method="post" class="mb-4">
          <input type="hidden" name="accion" value="enviar"/>

          <div class="row">
            <!-- Estudiante 1 -->
            <div class="col-md-6">
              <div class="card mb-3">
                <div class="card-header py-2"><strong>Datos del Estudiante 1</strong></div>
                <div class="card-body">
                  <!-- Cambiado a type="text" para ingreso por teclado -->
                  <div class="form-group">
                    <label for="id_est1">ID Estudiante 1 (obligatorio)</label>
                    <input type="text" class="form-control" id="id_est1" name="id_est1"
                           value="${idEst1}" required />
                    <small class="form-text text-muted">Ingresa tu ID tal como aparece en la base de datos.</small>
                  </div>
                  <div class="form-row">
                    <div class="form-group col-md-6">
                      <label>Nombre</label>
                      <input type="text" class="form-control" name="nom_est1" value="${param.nom_est1}" />
                    </div>
                    <div class="form-group col-md-6">
                      <label>Apellido</label>
                      <input type="text" class="form-control" name="ape_est1" value="${param.ape_est1}" />
                    </div>
                  </div>
                </div>
              </div>
            </div>

            <!-- Coestudiante (opcional) -->
            <div class="col-md-6">
              <div class="card mb-3">
                <div class="card-header py-2"><strong>Coestudiante (opcional)</strong></div>
                <div class="card-body">
                  <!-- También type="text" para teclado -->
                  <div class="form-group">
                    <label for="id_est2">ID Estudiante 2 (opcional)</label>
                    <input type="text" class="form-control" id="id_est2" name="id_est2" value="${idEst2}" />
                    <small class="form-text text-muted">Déjalo vacío si trabajas solo.</small>
                  </div>
                  <div class="form-row">
                    <div class="form-group col-md-6">
                      <label>Nombre</label>
                      <input type="text" class="form-control" name="nom_est2" value="${param.nom_est2}" />
                    </div>
                    <div class="form-group col-md-6">
                      <label>Apellido</label>
                      <input type="text" class="form-control" name="ape_est2" value="${param.ape_est2}" />
                    </div>
                  </div>
                </div>
              </div>
            </div>
          </div>

          <!-- Link de pago (OBLIGATORIO) -->
          <div class="card mb-3">
            <div class="card-header py-2"><strong>Soporte de pago</strong></div>
            <div class="card-body">
              <div class="form-group mb-0">
                <label for="link_pago">Link de pago (obligatorio)</label>
                <input type="url" class="form-control" id="link_pago" name="link_pago"
                       value="${linkPago}" required placeholder="https://..."/>
                <small class="form-text text-muted">
                  Pega el enlace al comprobante o soporte del pago (Drive, YouTube, sistema de pagos, etc.).
                </small>
              </div>
            </div>
          </div>

          <!-- Proyectos disponibles -->
          <div class="card">
            <div class="card-header py-2"><strong>Proyectos disponibles</strong></div>
            <div class="card-body p-0">
              <c:choose>
                <c:when test="${qDisponibles.rowCount > 0}">
                  <div class="table-responsive">
                    <table class="table table-hover mb-0">
                      <thead>
                        <tr>
                          <th style="width:60px;">Elegir</th>
                          <th>Proyecto</th>
                          <th>Descripción</th>
                        </tr>
                      </thead>
                      <tbody>
                        <c:forEach var="p" items="${qDisponibles.rows}">
                          <tr>
                            <td class="align-middle">
                              <input type="radio" name="id_proyecto_sel" value="${p.id_proyecto}" required />
                            </td>
                            <td class="align-middle font-weight-bold">${p.nombre_proyecto}</td>
                            <td class="align-middle text-muted">${p.descripcion}</td>
                          </tr>
                        </c:forEach>
                      </tbody>
                    </table>
                  </div>
                </c:when>
                <c:otherwise>
                  <div class="p-3">
                    <span class="text-muted">No hay proyectos disponibles por ahora.</span>
                  </div>
                </c:otherwise>
              </c:choose>
            </div>
          </div>

          <div class="mt-3 d-flex justify-content-end">
            <button type="submit" class="btn btn-primary-uts">
              <i class="fas fa-paper-plane mr-1"></i> Enviar solicitud
            </button>
          </div>
        </form>
      </c:if>

      <div class="text-right">
        <a class="btn btn-sm btn-outline-secondary" href="index_est.jsp">
          <i class="fas fa-arrow-left mr-1"></i> Volver
        </a>
      </div>

    </div>
  </section>
</main>

<footer class="container my-4 text-muted small">
  <i class="fas fa-shield-alt mr-1"></i> Sistema Seguro © 2025 — Universidad
</footer>

<script src="https://code.jquery.com/jquery-3.5.1.slim.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/popper.js@1.16.1/dist/umd/popper.min.js"></script>
<script src="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/js/bootstrap.min.js"></script>
</body>
</html>
