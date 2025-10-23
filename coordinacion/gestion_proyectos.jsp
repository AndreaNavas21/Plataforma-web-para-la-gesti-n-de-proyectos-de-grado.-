<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql" %>
<%@include file="/WEB-INF/jspf/conexion.jspf" %>

<!-- ===================== 0) Estado pendiente de asignación (bloqueo de nueva gestión) ===================== -->
<sql:query var="qPendientes" dataSource="${db}">
  SELECT COUNT(*) AS cnt
  FROM proyectos
  WHERE Estado_fk = 3
    AND (Director_fk IS NULL OR Evaluador_fk IS NULL)
</sql:query>
<c:set var="hayPendiente" value="${qPendientes.rows[0].cnt gt 0}" />

<!-- Lista de pendientes de asignación (detalle) -->
<sql:query var="qPendientesDetalle" dataSource="${db}">
  SELECT id_proyecto, nombre_proyecto, Director_fk, Evaluador_fk
  FROM proyectos
  WHERE Estado_fk = 3
    AND (Director_fk IS NULL OR Evaluador_fk IS NULL)
  ORDER BY id_proyecto DESC
</sql:query>

<!-- ===================== 1) Avanzar estado: 2 -> 3 (Gestionar) ===================== -->
<c:set var="avanzado" value="false" />
<c:if test="${param.action eq 'gestionar' and not empty param.id_proyecto}">
  <c:choose>
    <c:when test="${hayPendiente}">
      <c:set var="errGestionar" value="Debe asignar Director y Evaluador al proyecto pendiente antes de gestionar otro." />
    </c:when>
    <c:otherwise>
      <c:catch var="errGestionar">
        <sql:update dataSource="${db}">
          UPDATE proyectos
          SET Estado_fk = 3
          WHERE id_proyecto = ?
            AND Estado_fk = 2
          <sql:param value="${param.id_proyecto}" />
        </sql:update>
      </c:catch>
      <c:if test="${empty errGestionar}">
        <c:set var="avanzado" value="true" />
      </c:if>
    </c:otherwise>
  </c:choose>
</c:if>

<!-- Si avanzó o si solicitaron abrir el form, precargar datos del proyecto -->
<c:if test="${avanzado eq true or (param.action eq 'asignarForm' and not empty param.id_proyecto)}">
  <sql:query var="qAsignar" dataSource="${db}">
    SELECT id_proyecto, nombre_proyecto, descripcion, Director_fk, Evaluador_fk
    FROM proyectos
    WHERE id_proyecto = ?
    <sql:param value="${param.id_proyecto}" />
  </sql:query>
</c:if>

<!-- ===================== 2) Asignar Director/Evaluador con validaciones ===================== -->
<c:set var="asignado" value="false" />
<c:if test="${param.action eq 'asignar'
             and not empty param.id_proyecto
             and not empty param.director_fk
             and not empty param.evaluador_fk}">
  <!-- Validación: director != evaluador -->
  <c:choose>
    <c:when test="${param.director_fk eq param.evaluador_fk}">
      <c:set var="errAsignar" value="El Evaluador no puede ser el mismo que el Director." />
    </c:when>
    <c:otherwise>
      <!-- Validar existencia y rol del Director -->
      <sql:query var="qDir" dataSource="${db}">
        SELECT u.id_usuario, u.nombre, u.apellido
        FROM usuarios u
        INNER JOIN roles r ON u.id_rol = r.id_rol
        WHERE u.id_usuario = ?
          AND r.nombre_rol = 'DIRECTOR'
        <sql:param value="${param.director_fk}" />
      </sql:query>

      <!-- Validar existencia y rol del Evaluador -->
      <sql:query var="qEval" dataSource="${db}">
        SELECT u.id_usuario, u.nombre, u.apellido
        FROM usuarios u
        INNER JOIN roles r ON u.id_rol = r.id_rol
        WHERE u.id_usuario = ?
          AND r.nombre_rol = 'EVALUADOR'
        <sql:param value="${param.evaluador_fk}" />
      </sql:query>

      <c:choose>
        <c:when test="${qDir.rowCount eq 0}">
          <c:set var="errAsignar" value="El ID de Director no existe o no tiene rol DIRECTOR." />
        </c:when>
        <c:when test="${qEval.rowCount eq 0}">
          <c:set var="errAsignar" value="El ID de Evaluador no existe o no tiene rol EVALUADOR." />
        </c:when>
        <c:otherwise>
          <c:catch var="errAsignarSql">
            <sql:update dataSource="${db}">
              UPDATE proyectos
              SET Director_fk = ?, Evaluador_fk = ?
              WHERE id_proyecto = ?
                AND Estado_fk >= 3
              <sql:param value="${param.director_fk}" />
              <sql:param value="${param.evaluador_fk}" />
              <sql:param value="${param.id_proyecto}" />
            </sql:update>
          </c:catch>
          <c:if test="${empty errAsignarSql}">
            <c:set var="asignado" value="true" />
          </c:if>
          <c:if test="${not empty errAsignarSql}">
            <c:set var="errAsignar" value="${errAsignarSql}" />
          </c:if>
        </c:otherwise>
      </c:choose>
    </c:otherwise>
  </c:choose>
</c:if>

<!-- ===================== 3) Listados ===================== -->

<!-- 3.1) Proyectos en estado 2 (Elegido por estudiante) -->
<sql:query var="proyElegidos" dataSource="${db}">
  SELECT p.id_proyecto, p.nombre_proyecto, p.descripcion, p.link_pago
  FROM proyectos p
  WHERE p.Estado_fk = 2
  ORDER BY p.id_proyecto DESC
</sql:query>

<!-- 3.2) Seguimiento (estado >= 3) con nombres por subconsultas y link_proyecto -->
<sql:query var="proySeguimiento" dataSource="${db}">
  SELECT 
    p.id_proyecto,
    p.nombre_proyecto,
    p.descripcion,
    p.link_proyecto,
    p.Estado_fk,
    ep.nombre_estado,

    p.Director_fk,
    (SELECT CONCAT(u.nombre,' ',u.apellido)
       FROM usuarios u WHERE u.id_usuario = p.Director_fk) AS director_nombre,

    p.Evaluador_fk,
    (SELECT CONCAT(u.nombre,' ',u.apellido)
       FROM usuarios u WHERE u.id_usuario = p.Evaluador_fk) AS evaluador_nombre,

    p.Estudiante1_fk,
    (SELECT CONCAT(u1.nombre,' ',u1.apellido)
       FROM usuarios u1 WHERE u1.id_usuario = p.Estudiante1_fk) AS est1_nombre,

    p.Estudiante2_fk,
    (SELECT CONCAT(u2.nombre,' ',u2.apellido)
       FROM usuarios u2 WHERE u2.id_usuario = p.Estudiante2_fk) AS est2_nombre,

    ip.obs_estudiante,
    ip.obs_director,
    ip.obs_evaluador
  FROM proyectos p
  LEFT JOIN estado_proyecto ep ON ep.id_estado = p.Estado_fk
  LEFT JOIN informe_proyecto ip ON ip.proyecto_fk = p.id_proyecto
  WHERE p.Estado_fk >= 3
  ORDER BY p.id_proyecto DESC
</sql:query>



<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8"/>
  <meta name="viewport" content="width=device-width, initial-scale=1"/>
  <title>Coordinador — Gestionar proyectos</title>

  <!-- Bootstrap 4 -->
  <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css"/>
  <!-- Font Awesome -->
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/5.15.4/css/all.min.css"/>

  <style>
    :root{ --uts-primary:#C3D730; --uts-gray:#B3B3B3; --text-dark:#212529; --bg-soft:#F7F9FB; }
    html,body{height:100%}
    body{ font-family:"Segoe UI", Tahoma, Geneva, Verdana, sans-serif; background-color:var(--bg-soft); color:var(--text-dark); margin:0; }
    .topbar{ background:#fff; border-bottom:4px solid var(--uts-primary); }
    .brand-lockup{ display:flex; align-items:center; gap:.75rem; font-weight:700; letter-spacing:.2px; }
    .brand-badge{ width:40px; height:40px; border-radius:6px; background:var(--uts-primary); display:flex; align-items:center; justify-content:center; color:#23310b; }
    .brand-title small{ display:block; font-weight:500; color:#6c757d; letter-spacing:.3px; }
    .page-wrap{ min-height: calc(100vh - 56px - 56px); padding:2rem 1rem; }
    .panel{ background:#fff; border-radius:.75rem; border:1px solid #e9ecef; box-shadow:0 8px 24px rgba(0,0,0,.06); }
    .panel-head{ padding:1.25rem 1.25rem .75rem; border-bottom:1px solid #eef0f2; background-image:linear-gradient(180deg,#ffffff,#fbfcfd); }
    .panel-kicker{ display:inline-block; font-size:.75rem; font-weight:600; color:#596068; text-transform:uppercase; letter-spacing:.08em; margin-bottom:.25rem; }
    .panel-title{ font-size:1.35rem; font-weight:700; margin:0; }
    .panel-sub{ font-size:.95rem; color:#6b7280; margin:.25rem 0 0; }
    .panel-accent{ height:4px; width:100%; background:var(--uts-primary); }
    .panel-body{ padding:1.25rem; }
    .table thead th{ border-top:0; background:#f8fafc; }
    .badge-state{ background: var(--uts-primary); color:#1f2a1c; font-weight:700; }
    .btn-primary-uts{ display:inline-flex; align-items:center; justify-content:center; padding:.5rem .9rem; font-weight:700; background:#1f2a1c; border:none; border-radius:.5rem; color:#fff; transition: transform .06s ease, box-shadow .2s ease, background .2s ease; }
    .btn-primary-uts:hover{ transform: translateY(-1px); box-shadow:0 10px 20px rgba(0,0,0,.08); background:#27341f; color:#fff; text-decoration:none; }
    .btn-ghost{ background:#f5f7fa; border:1px solid #e9ecef; color:#1f2a1c; font-weight:600; border-radius:.5rem; }
    .btn-ghost:hover{ background:#eef1f5; color:#1f2a1c; }
    .monospace{ font-family: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, "Liberation Mono","Courier New", monospace; }
    textarea{ resize: vertical; }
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
        <a class="btn btn-sm btn-outline-dark" href="index_cordi.jsp">
          <i class="fas fa-arrow-left" aria-hidden="true"></i> Volver
        </a>
      </div>
    </div>
  </header>

  <!-- Contenido -->
  <main class="page-wrap">
    <div class="container">

      <!-- Mensajes -->
      <c:if test="${avanzado eq true}">
        <div class="alert alert-success"><i class="fas fa-check-circle mr-2"></i> El proyecto avanzó al estado 3 (Asignado para estudiante).</div>
      </c:if>
      <c:if test="${asignado eq true}">
        <div class="alert alert-success"><i class="fas fa-check-circle mr-2"></i> Director y Evaluador asignados correctamente.</div>
      </c:if>
      <c:if test="${not empty errGestionar}">
        <div class="alert alert-danger"><i class="fas fa-exclamation-triangle mr-2"></i> <c:out value="${errGestionar}"/></div>
      </c:if>
      <c:if test="${not empty errAsignar}">
        <div class="alert alert-danger"><i class="fas fa-exclamation-triangle mr-2"></i> <c:out value="${errAsignar}"/></div>
      </c:if>

      <!-- Aviso de pendientes -->
      <c:if test="${hayPendiente}">
        <div class="alert alert-warning">
          <i class="fas fa-exclamation-circle mr-2"></i>
          Tienes proyectos en estado 3 sin asignación completa. Debes asignar **Director** y **Evaluador** antes de gestionar otro proyecto de estado 2.
        </div>

        <!-- Listado de asignación pendiente -->
        <section class="panel mb-4">
          <div class="panel-head">
            <span class="panel-kicker">Pendiente</span>
            <h2 class="panel-title">Proyectos en estado 3 sin asignación completa</h2>
            <p class="panel-sub">Seleccione uno para completar la asignación.</p>
          </div>
          <div class="panel-accent"></div>
          <div class="panel-body">
            <div class="table-responsive">
              <table class="table table-hover">
                <thead>
                  <tr>
                    <th style="width:110px;">ID</th>
                    <th>Nombre</th>
                    <th style="width:160px;">Director</th>
                    <th style="width:160px;">Evaluador</th>
                    <th style="width:140px;">Acción</th>
                  </tr>
                </thead>
                <tbody>
                  <c:forEach var="pp" items="${qPendientesDetalle.rows}">
                    <tr>
                      <td class="monospace">#<c:out value="${pp.id_proyecto}"/></td>
                      <td><c:out value="${pp.nombre_proyecto}"/></td>
                      <td><c:out value="${pp.Director_fk}"/></td>
                      <td><c:out value="${pp.Evaluador_fk}"/></td>
                      <td>
                        <a class="btn btn-sm btn-primary-uts"
                           href="gestion_proyectos.jsp?action=asignarForm&id_proyecto=${pp.id_proyecto}">
                          <i class="fas fa-user-check"></i> Asignar
                        </a>
                      </td>
                    </tr>
                  </c:forEach>
                </tbody>
              </table>
            </div>
          </div>
        </section>
      </c:if>

      <!-- Panel 1: Proyectos en estado 2 (Elegido por estudiante) -->
      <section class="panel mb-4">
        <div class="panel-head">
          <span class="panel-kicker">Gestión</span>
          <h1 class="panel-title">Proyectos — Estado 2 (Elegido por estudiante)</h1>
          <p class="panel-sub">Revisa el link de pago y, si es válido, avanza a estado 3 para asignar Director y Evaluador.</p>
        </div>
        <div class="panel-accent"></div>

        <div class="panel-body">
          <c:choose>
            <c:when test="${proyElegidos.rowCount gt 0}">
              <div class="table-responsive">
                <table class="table table-hover">
                  <thead>
                    <tr>
                      <th style="width:110px;">ID</th>
                      <th style="width:260px;">Nombre</th>
                      <th>Descripción</th>
                      <th style="width:260px;">Link de pago</th>
                      <th style="width:140px;">Acción</th>
                    </tr>
                  </thead>
                  <tbody>
                    <c:forEach var="p" items="${proyElegidos.rows}">
                      <tr>
                        <td class="monospace">#<c:out value='${p.id_proyecto}'/></td>
                        <td><c:out value='${p.nombre_proyecto}'/></td>
                        <td><div style="max-width:720px; white-space:pre-wrap;"><c:out value='${p.descripcion}'/></div></td>
                        <td>
                          <div style="max-width: 260px; word-break: break-all;">
                            <a href="<c:out value='${p.link_pago}'/>" target="_blank" rel="noopener">
                              <c:out value='${p.link_pago}'/>
                            </a>
                          </div>
                        </td>
                        <td>
                          <c:choose>
                            <c:when test="${hayPendiente}">
                              <span class="text-muted">Completa la asignación pendiente</span>
                            </c:when>
                            <c:otherwise>
                              <a class="btn btn-sm btn-primary-uts"
                                 href="gestion_proyectos.jsp?action=gestionar&id_proyecto=${p.id_proyecto}">
                                <i class="fas fa-tasks"></i> Gestionar
                              </a>
                            </c:otherwise>
                          </c:choose>
                        </td>
                      </tr>
                    </c:forEach>
                  </tbody>
                </table>
              </div>
            </c:when>
            <c:otherwise>
              <div class="alert alert-light border">
                <i class="fas fa-info-circle mr-2"></i> No hay proyectos en estado 2 por ahora.
              </div>
            </c:otherwise>
          </c:choose>
        </div>
      </section>

      <!-- Formulario de Asignación (si se avanzó o si se solicitó abrir) -->
      <c:if test="${(avanzado eq true or param.action eq 'asignarForm') and qAsignar.rowCount gt 0}">
        <c:set var="pa" value="${qAsignar.rows[0]}"/>
        <section class="panel mb-4">
          <div class="panel-head">
            <span class="panel-kicker">Asignación</span>
            <h2 class="panel-title">Asignar Director y Evaluador — Proyecto #<c:out value='${pa.id_proyecto}'/></h2>
            <p class="panel-sub">El proyecto ya está en estado 3. Registre Director y Evaluador (IDs válidos y roles correctos).</p>
          </div>
          <div class="panel-accent"></div>
          <div class="panel-body">
            <form method="post" action="gestion_proyectos.jsp" novalidate>
              <input type="hidden" name="action" value="asignar"/>
              <input type="hidden" name="id_proyecto" value="<c:out value='${pa.id_proyecto}'/>"/>

              <div class="form-row">
                <div class="form-group col-md-6">
                  <label for="director_fk">ID Director <span class="text-danger">*</span></label>
                  <input type="number" min="1" step="1" class="form-control" id="director_fk" name="director_fk" required
                         value="<c:out value='${pa.Director_fk}'/>"/>
                  <small class="form-text text-muted">Debe existir en usuarios con rol DIRECTOR.</small>
                </div>
                <div class="form-group col-md-6">
                  <label for="evaluador_fk">ID Evaluador <span class="text-danger">*</span></label>
                  <input type="number" min="1" step="1" class="form-control" id="evaluador_fk" name="evaluador_fk" required
                         value="<c:out value='${pa.Evaluador_fk}'/>"/>
                  <small class="form-text text-muted">Debe existir en usuarios con rol EVALUADOR y no ser el mismo del Director.</small>
                </div>
              </div>

              <div class="d-flex align-items-center">
                <button type="submit" class="btn btn-primary-uts mr-2">
                  <i class="fas fa-save"></i> Guardar asignación
                </button>
                <a href="gestion_proyectos.jsp" class="btn btn-ghost">
                  <i class="fas fa-list"></i> Volver al listado
                </a>
              </div>
            </form>
          </div>
        </section>
      </c:if>

      <!-- Panel 2: Seguimiento (estado 3 en adelante, solo lectura) -->
      <section class="panel">
  <div class="panel-head">
    <span class="panel-kicker">Seguimiento</span>
    <h2 class="panel-title">Proyectos — Estado 3 en adelante</h2>
    <p class="panel-sub">Solo lectura. Incluye director, evaluador, estudiantes, estado y observaciones.</p>
  </div>
  <div class="panel-accent"></div>

  <div class="panel-body">
    <c:choose>
      <c:when test="${proySeguimiento.rowCount gt 0}">
        <div class="table-responsive">
          <table class="table table-hover">
            <thead>
              <tr>
                <th style="width:80px;">ID</th>
                <th style="width:220px;">Nombre</th>
                <th>Descripción</th>
                <th style="width:180px;">Estado</th>
                <th style="width:240px;">Director</th>
                <th style="width:240px;">Evaluador</th>
                <th style="width:260px;">Estudiantes</th>
                <th style="width:220px;">Link del proyecto</th>
                <th>Obs. Estudiante</th>
                <th>Obs. Director</th>
                <th>Obs. Evaluador</th>
              </tr>
            </thead>
           <tbody>
            <c:forEach var="s" items="${proySeguimiento.rows}">
              <tr>
                <td class="monospace">#${s['id_proyecto']}</td>
                <td>${s['nombre_proyecto']}</td>
                <td><div style="max-width:380px; white-space:pre-wrap;">${s['descripcion']}</div></td>
                <td><span class="badge badge-state">${empty s['nombre_estado'] ? s['Estado_fk'] : s['nombre_estado']}</span></td>

                <!-- Director -->
                <td>
                  <c:choose>
                    <c:when test="${not empty s['Director_fk']}">
                      <span class="monospace">#${s['Director_fk']}</span> — 
                      <c:out value="${s['director_nombre']}"/>
                    </c:when>
                    <c:otherwise><span class="text-muted">No asignado</span></c:otherwise>
                  </c:choose>
                </td>

                <!-- Evaluador -->
                <td>
                  <c:choose>
                    <c:when test="${not empty s['Evaluador_fk']}">
                      <span class="monospace">#${s['Evaluador_fk']}</span> — 
                      <c:out value="${s['evaluador_nombre']}"/>
                    </c:when>
                    <c:otherwise><span class="text-muted">No asignado</span></c:otherwise>
                  </c:choose>
                </td>

                <!-- Estudiantes -->
                <td>
                  <div style="max-width:260px;">
                    <div>
                      <strong>Est. 1:</strong>
                      <c:choose>
                        <c:when test="${not empty s['Estudiante1_fk']}">
                          <span class="monospace">#${s['Estudiante1_fk']}</span> — 
                          <c:out value="${s['est1_nombre']}"/>
                        </c:when>
                        <c:otherwise><span class="text-muted">—</span></c:otherwise>
                      </c:choose>
                    </div>
                    <div>
                      <strong>Est. 2:</strong>
                      <c:choose>
                        <c:when test="${not empty s['Estudiante2_fk']}">
                          <span class="monospace">#${s['Estudiante2_fk']}</span> — 
                          <c:out value="${s['est2_nombre']}"/>
                        </c:when>
                        <c:otherwise><span class="text-muted">—</span></c:otherwise>
                      </c:choose>
                    </div>
                  </div>
                </td>

                <!-- Link del proyecto -->
                <td>
                  <c:choose>
                    <c:when test="${not empty s['link_proyecto']}">
                      <div style="max-width:220px; word-break:break-all;">
                        <a href="${s['link_proyecto']}" target="_blank" rel="noopener">${s['link_proyecto']}</a>
                      </div>
                    </c:when>
                    <c:otherwise><span class="text-muted">—</span></c:otherwise>
                  </c:choose>
                </td>

                <!-- Observaciones -->
                <td><div style="max-width:240px; white-space:pre-wrap;">${s['obs_estudiante']}</div></td>
                <td><div style="max-width:240px; white-space:pre-wrap;">${s['obs_director']}</div></td>
                <td><div style="max-width:240px; white-space:pre-wrap;">${s['obs_evaluador']}</div></td>
              </tr>
            </c:forEach>
          </tbody>
          </table>
        </div>
      </c:when>
      <c:otherwise>
        <div class="alert alert-light border">
          <i class="fas fa-info-circle mr-2"></i> Aún no hay proyectos en estado 3 o superior.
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
      <div class="small"><i class="fas fa-shield-alt mr-1" aria-hidden="true"></i> Sistema Seguro © 2025 — Universidad</div>
      <div class="small muted mt-2 mt-md-0">Soporte: <a href="mailto:soporte@universidad.edu">soporte@universidad.edu</a></div>
    </div>
  </footer>

  <!-- JS -->
  <script src="https://code.jquery.com/jquery-3.5.1.slim.min.js"></script>
  <script src="https://cdn.jsdelivr.net/npm/popper.js@1.16.1/dist/umd/popper.min.js"></script>
  <script src="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/js/bootstrap.min.js"></script>
</body>
</html>
