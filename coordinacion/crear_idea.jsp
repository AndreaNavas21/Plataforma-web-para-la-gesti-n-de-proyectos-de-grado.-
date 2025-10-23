<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@include file="/WEB-INF/jspf/conexion.jspf" %>

<%
  // Lógica simplificada basada en parámetros.
%>

<!-- ===================== 1) CREAR ===================== -->
<c:set var="creado" value="false"/>
<c:if test="${empty param.action and not empty param.nombre_proyecto and not empty param.descripcion}">
  <c:catch var="errCrear">
    <sql:update dataSource="${db}">
      INSERT INTO proyectos (nombre_proyecto, descripcion, Estado_fk)
      VALUES (?, ?, 1)
      <sql:param value="${param.nombre_proyecto}" />
      <sql:param value="${param.descripcion}" />
    </sql:update>
  </c:catch>
  <c:if test="${empty errCrear}">
    <c:set var="creado" value="true"/>
  </c:if>
</c:if>

<!-- ===================== 2) ELIMINAR ===================== -->
<c:set var="eliminado" value="false"/>
<c:if test="${param.action eq 'delete' and not empty param.id_proyecto}">
  <c:catch var="errDelete">
    <sql:update dataSource="${db}">
      DELETE FROM proyectos
      WHERE id_proyecto = ?
        AND Estado_fk = 1
      <sql:param value="${param.id_proyecto}" />
    </sql:update>
  </c:catch>
  <c:if test="${empty errDelete}">
    <c:set var="eliminado" value="true"/>
  </c:if>
</c:if>

<!-- ===================== 3) ACTUALIZAR (EDITAR) ===================== -->
<c:set var="actualizado" value="false"/>
<c:if test="${param.action eq 'update' and not empty param.id_proyecto and not empty param.nombre_proyecto and not empty param.descripcion}">
  <c:catch var="errUpdate">
    <sql:update dataSource="${db}">
      UPDATE proyectos
      SET nombre_proyecto = ?, descripcion = ?
      WHERE id_proyecto = ?
        AND Estado_fk = 1
      <sql:param value="${param.nombre_proyecto}" />
      <sql:param value="${param.descripcion}" />
      <sql:param value="${param.id_proyecto}" />
    </sql:update>
  </c:catch>
  <c:if test="${empty errUpdate}">
    <c:set var="actualizado" value="true"/>
  </c:if>
</c:if>

<!-- ===================== 4) CONSULTA PARA EDITAR (PRE-CARGA) ===================== -->
<c:if test="${param.action eq 'edit' and not empty param.id_proyecto}">
  <sql:query var="qEdit" dataSource="${db}">
    SELECT id_proyecto, nombre_proyecto, descripcion
    FROM proyectos
    WHERE id_proyecto = ?
      AND Estado_fk = 1
    <sql:param value="${param.id_proyecto}" />
  </sql:query>
</c:if>

<!-- ===================== 5) LISTADO SIEMPRE ACTUALIZADO ===================== -->
<sql:query var="proyectos" dataSource="${db}">
  SELECT id_proyecto, nombre_proyecto, descripcion, Estado_fk
  FROM proyectos
  WHERE Estado_fk = 1
  ORDER BY id_proyecto DESC
</sql:query>

<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1"/>
  <title>Coordinador — Crear / Editar / Eliminar proyectos disponibles</title>

  <!-- Bootstrap 4 -->
  <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css"/>
  <!-- Font Awesome -->
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css"/>

  <style>
    :root{
      --uts-primary:#C3D730;
      --uts-gray:#B3B3B3;
      --text-dark:#212529;
      --bg-soft:#F7F9FB;
    }
    html,body{height:100%}
    body{
      font-family:"Segoe UI", Tahoma, Geneva, Verdana, sans-serif;
      background-color:var(--bg-soft);
      color:var(--text-dark); margin:0;
    }
    .topbar{ background:#fff; border-bottom:4px solid var(--uts-primary); }
    .brand-lockup{ display:flex; align-items:center; gap:.75rem; font-weight:700; letter-spacing:.2px; }
    .brand-badge{
      width:40px; height:40px; border-radius:6px; background:var(--uts-primary);
      display:flex; align-items:center; justify-content:center; color:#23310b;
    }
    .brand-title small{ display:block; font-weight:500; color:#6c757d; letter-spacing:.3px; }

    .page-wrap{ min-height: calc(100vh - 56px - 56px); padding:2rem 1rem; }

    .panel{
      background:#fff; border-radius:.75rem; border:1px solid #e9ecef;
      box-shadow:0 8px 24px rgba(0,0,0,.06);
    }
    .panel-head{
      padding:1.25rem 1.25rem .75rem; border-bottom:1px solid #eef0f2;
      background-image: linear-gradient(180deg, #ffffff, #fbfcfd);
    }
    .panel-kicker{ display:inline-block; font-size:.75rem; font-weight:600; color:#596068; text-transform:uppercase; letter-spacing:.08em; margin-bottom:.25rem; }
    .panel-title{ font-size:1.35rem; font-weight:700; margin:0; }
    .panel-sub{ font-size:.95rem; color:#6b7280; margin:.25rem 0 0; }
    .panel-accent{ height:4px; width:100%; background:var(--uts-primary); }
    .panel-body{ padding:1.25rem; }

    .btn-primary-uts{
      display:inline-flex; align-items:center; justify-content:center;
      padding:.65rem 1rem; font-weight:700;
      background:#1f2a1c; border:none; border-radius:.5rem; color:#fff;
      transition: transform .06s ease, box-shadow .2s ease, background .2s ease;
    }
    .btn-primary-uts:hover{ transform: translateY(-1px); box-shadow:0 10px 20px rgba(0,0,0,.08); background:#27341f; color:#fff; text-decoration:none; }
    .btn-primary-uts i{ margin-right:.5rem; }

    .btn-ghost{
      background:#f5f7fa; border:1px solid #e9ecef; color:#1f2a1c; font-weight:600; border-radius:.5rem;
    }
    .btn-ghost:hover{ background:#eef1f5; color:#1f2a1c; }

    .table thead th{ border-top:0; background:#f8fafc; }
    .badge-state{ background: var(--uts-primary); color:#1f2a1c; font-weight:700; }

    textarea{ resize: vertical; }
    .monospace{ font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, "Liberation Mono", "Courier New", monospace; }
  </style>
</head>
<body>

  <!-- Encabezado -->
  <header class="topbar">
    <div class="container d-flex align-items-center justify-content-between py-2">
      <div class="brand-lockup">
        <div class="brand-badge" aria-hidden="true"><i class="fas fa-graduation-cap"></i></div>
        <div class="brand-title">
          <span>Sistema de Proyectos</span>
          <small>Gestión y Aprobación de Proyectos de Grado</small>
        </div>
      </div>

      <div class="d-flex align-items-center">
        <span class="badge mr-3" style="background: var(--uts-gray); color:#1f2a1c; font-weight:600;">Coordinador</span>
        <a class="btn btn-sm btn-outline-dark" href="../index.jsp">
          <i class="fas fa-sign-out-alt" aria-hidden="true"></i> Cerrar sesión
        </a>
      </div>
    </div>
  </header>

  <!-- Contenido -->
  <main class="page-wrap">
    <div class="container">

      <!-- Bloque: Crear idea -->
      <section class="panel mb-4">
        <div class="panel-head">
          <span class="panel-kicker">Nuevo registro</span>
          <h1 class="panel-title">Crear idea de proyecto</h1>
          <p class="panel-sub">El estado se asigna automáticamente a <strong>Disponible (1)</strong>.</p>
        </div>
        <div class="panel-accent"></div>

        <div class="panel-body">
          <!-- Mensajes de operación -->
          <c:if test="${creado eq true}">
            <div class="alert alert-success" role="alert">
              <i class="fas fa-check-circle mr-2"></i> Proyecto creado correctamente.
            </div>
          </c:if>
          <c:if test="${actualizado eq true}">
            <div class="alert alert-success" role="alert">
              <i class="fas fa-check-circle mr-2"></i> Proyecto actualizado correctamente.
            </div>
          </c:if>
          <c:if test="${eliminado eq true}">
            <div class="alert alert-success" role="alert">
              <i class="fas fa-check-circle mr-2"></i> Proyecto eliminado correctamente.
            </div>
          </c:if>

          <c:if test="${not empty errCrear}">
            <div class="alert alert-danger" role="alert">
              <i class="fas fa-exclamation-triangle mr-2"></i> Error al crear.
              <div class="small mt-1"><code><c:out value='${errCrear}'/></code></div>
            </div>
          </c:if>
          <c:if test="${not empty errUpdate}">
            <div class="alert alert-danger" role="alert">
              <i class="fas fa-exclamation-triangle mr-2"></i> Error al actualizar.
              <div class="small mt-1"><code><c:out value='${errUpdate}'/></code></div>
            </div>
          </c:if>
          <c:if test="${not empty errDelete}">
            <div class="alert alert-danger" role="alert">
              <i class="fas fa-exclamation-triangle mr-2"></i> Error al eliminar.
              <div class="small mt-1"><code><c:out value='${errDelete}'/></code></div>
            </div>
          </c:if>

          <!-- Formulario crear (misma página) -->
          <form method="post" action="crear_idea.jsp" novalidate>
            <div class="form-group">
              <label for="nombre_proyecto">Nombre del proyecto <span class="text-danger">*</span></label>
              <input type="text"
                     class="form-control"
                     id="nombre_proyecto"
                     name="nombre_proyecto"
                     maxlength="255"
                     required
                     value="<c:out value='${param.nombre_proyecto}'/>"
                     placeholder="Ej. Plataforma de gestión académica"/>
              <small class="form-text text-muted">Máximo 255 caracteres.</small>
            </div>

            <div class="form-group">
              <label for="descripcion">Descripción <span class="text-danger">*</span></label>
              <textarea class="form-control"
                        id="descripcion"
                        name="descripcion"
                        rows="4"
                        required
                        placeholder="Describe brevemente el objetivo del proyecto y su alcance."><c:out value='${param.descripcion}'/></textarea>
            </div>

            <div class="d-flex align-items-center">
              <button type="submit" class="btn btn-primary-uts mr-2">
                <i class="fas fa-plus-circle"></i> Crear proyecto
              </button>
              <a href="index_cordi.jsp" class="btn btn-ghost">
                <i class="fas fa-arrow-left"></i> Volver al panel
              </a>
            </div>
          </form>
        </div>
      </section>

      <!-- Bloque: Editar (si se solicita) -->
      <c:if test="${param.action eq 'edit'}">
        <c:if test="${qEdit.rowCount gt 0}">
          <c:set var="e" value="${qEdit.rows[0]}"/>
          <section class="panel mb-4">
            <div class="panel-head">
              <span class="panel-kicker">Edición</span>
              <h2 class="panel-title">Editar proyecto #<c:out value='${e.id_proyecto}'/></h2>
              <p class="panel-sub">Solo es posible editar proyectos en estado <strong>Disponible (1)</strong>.</p>
            </div>
            <div class="panel-accent"></div>
            <div class="panel-body">
              <form method="post" action="crear_idea.jsp" novalidate>
                <input type="hidden" name="action" value="update"/>
                <input type="hidden" name="id_proyecto" value="<c:out value='${e.id_proyecto}'/>"/>

                <div class="form-group">
                  <label for="nombre_edit">Nombre del proyecto <span class="text-danger">*</span></label>
                  <input type="text"
                         class="form-control"
                         id="nombre_edit"
                         name="nombre_proyecto"
                         maxlength="255"
                         required
                         value="<c:out value='${e.nombre_proyecto}'/>"/>
                </div>

                <div class="form-group">
                  <label for="desc_edit">Descripción <span class="text-danger">*</span></label>
                  <textarea class="form-control"
                            id="desc_edit"
                            name="descripcion"
                            rows="4"
                            required><c:out value='${e.descripcion}'/></textarea>
                </div>

                <div class="d-flex align-items-center">
                  <button type="submit" class="btn btn-primary-uts mr-2">
                    <i class="fas fa-save"></i> Guardar cambios
                  </button>
                  <a href="crear_idea.jsp" class="btn btn-ghost">
                    <i class="fas fa-times"></i> Cancelar
                  </a>
                </div>
              </form>
            </div>
          </section>
        </c:if>
      </c:if>

      <!-- Bloque: Listado de proyectos disponibles -->
      <section class="panel">
        <div class="panel-head">
          <span class="panel-kicker">Listado</span>
          <h2 class="panel-title">Proyectos disponibles</h2>
          <p class="panel-sub">Se muestran proyectos con estado <strong>Disponible (1)</strong>.</p>
        </div>
        <div class="panel-accent"></div>

        <div class="panel-body">
          <c:choose>
            <c:when test="${proyectos.rowCount gt 0}">
              <div class="table-responsive">
                <table class="table table-hover mb-0">
                  <thead>
                    <tr>
                      <th style="width:110px;">ID</th>
                      <th style="width:260px;">Nombre</th>
                      <th>Descripción</th>
                      <th style="width:140px;">Estado</th>
                      <th style="width:170px;">Acciones</th>
                    </tr>
                  </thead>
                  <tbody>
                    <c:forEach var="p" items="${proyectos.rows}">
                      <tr>
                        <td class="monospace">#<c:out value='${p.id_proyecto}'/></td>
                        <td><c:out value='${p.nombre_proyecto}'/></td>
                        <td>
                          <div style="max-width: 720px; white-space: pre-wrap;">
                            <c:out value='${p.descripcion}'/>
                          </div>
                        </td>
                        <td><span class="badge badge-state">Disponible</span></td>
                        <td>
                          <a class="btn btn-sm btn-outline-primary mb-1"
                             href="crear_idea.jsp?action=edit&id_proyecto=${p.id_proyecto}">
                            <i class="fas fa-edit"></i> Editar
                          </a>
                          <a class="btn btn-sm btn-outline-danger mb-1"
                             href="crear_idea.jsp?action=delete&id_proyecto=${p.id_proyecto}"
                             onclick="return confirm('¿Eliminar el proyecto #${p.id_proyecto}? Esta acción no se puede deshacer.');">
                            <i class="fas fa-trash-alt"></i> Eliminar
                          </a>
                        </td>
                      </tr>
                    </c:forEach>
                  </tbody>
                </table>
              </div>
            </c:when>
            <c:otherwise>
              <div class="alert alert-light border" role="alert">
                <i class="fas fa-info-circle mr-2"></i>
                No hay proyectos disponibles por ahora.
              </div>
            </c:otherwise>
          </c:choose>
        </div>
      </section>

    </div>
  </main>

  <!-- Pie -->
  <footer class="site-footer">
    <div class="container d-flex flex-column flex-md-row align-items-center justify-content-between py-3">
      <div class="small">
        <i class="fas fa-shield-alt mr-1" aria-hidden="true"></i>
        Sistema Seguro © 2025 — Universidad
      </div>
      <div class="small muted mt-2 mt-md-0">
        Soporte: <a href="mailto:soporte@universidad.edu">soporte@universidad.edu</a>
      </div>
    </div>
  </footer>

  <!-- JS -->
  <script src="https://code.jquery.com/jquery-3.5.1.slim.min.js"></script>
  <script src="https://cdn.jsdelivr.net/npm/popper.js@1.16.1/dist/umd/popper.min.js"></script>
  <script src="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/js/bootstrap.min.js"></script>
</body>
</html>
