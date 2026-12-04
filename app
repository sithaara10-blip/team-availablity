<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Team Availability Tracker</title>
    <style>
        body {
            font-family: system-ui, -apple-system, sans-serif;
            background-color: #f8fafc;
            color: #0f172a;
            max-width: 920px;
            margin: 40px auto;
            padding: 0 20px;
        }
        .summary-bar {
            display: flex;
            flex-wrap: wrap;
            gap: 12px;
            margin-bottom: 24px;
        }
        .pill {
            background: #ffffff;
            padding: 8px 14px;
            border-radius: 999px;
            font-size: 0.88rem;
            font-weight: 600;
            box-shadow: 0 2px 6px rgba(15, 23, 42, 0.05);
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .dot {
            width: 10px;
            height: 10px;
            border-radius: 50%;
            display: inline-block;
        }
        .dot-Available { background-color: #16a34a; }
        .dot-Busy { background-color: #dc2626; }
        .dot-In-a-Meeting { background-color: #d97706; }
        .dot-Away { background-color: #eab308; }
        .dot-Offline { background-color: #64748b; }

        .layout {
            display: grid;
            grid-template-columns: 1fr 1.4fr;
            gap: 24px;
            align-items: start;
        }
        @media (max-width: 720px) {
            .layout { grid-template-columns: 1fr; }
        }
        .card {
            background: #ffffff;
            padding: 22px;
            border-radius: 12px;
            box-shadow: 0 4px 12px rgba(15, 23, 42, 0.06);
        }
        h2 {
            margin-top: 0;
            font-size: 1.2rem;
        }
        label {
            display: block;
            font-size: 0.88rem;
            font-weight: 600;
            margin-bottom: 5px;
        }
        input, select {
            width: 100%;
            padding: 9px 11px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            font-size: 0.94rem;
            margin-bottom: 14px;
            box-sizing: border-box;
            background: #fff;
        }
        button {
            padding: 10px 16px;
            border: none;
            border-radius: 8px;
            font-size: 0.95rem;
            font-weight: 600;
            cursor: pointer;
        }
        .btn-primary {
            width: 100%;
            background-color: #0284c7;
            color: #ffffff;
        }
        .btn-primary:hover {
            background-color: #0369a1;
        }
        .member-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
            padding: 14px 0;
            border-bottom: 1px solid #e2e8f0;
        }
        .member-row:last-child {
            border-bottom: none;
        }
        .member-name {
            font-weight: 700;
            font-size: 1rem;
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .member-role {
            font-size: 0.84rem;
            color: #64748b;
            margin-top: 2px;
        }
        .member-note {
            font-size: 0.84rem;
            color: #334155;
            margin-top: 4px;
            font-style: italic;
        }
        .member-actions {
            display: flex;
            align-items: center;
            gap: 8px;
        }
        .status-select {
            width: auto;
            margin-bottom: 0;
            padding: 6px 10px;
            font-size: 0.85rem;
            font-weight: 600;
        }
        .btn-remove {
            background: transparent;
            color: #94a3b8;
            padding: 4px 8px;
            font-size: 1rem;
        }
        .btn-remove:hover {
            color: #dc2626;
        }
        .empty-msg {
            color: #64748b;
            font-size: 0.9rem;
        }
    </style>
</head>
<body>

    <!-- Live Availability Summary -->
    <div class="summary-bar" id="summaryBar"></div>

    <div class="layout">
        <!-- Add Team Member Panel -->
        <div class="card">
            <h2>Add Team Member</h2>

            <label for="memberName">Name *</label>
            <input type="text" id="memberName" placeholder="e.g., Sithaara">

            <label for="memberRole">Role / Team *</label>
            <input type="text" id="memberRole" placeholder="e.g., Frontend Engineer">

            <label for="memberStatus">Initial Status</label>
            <select id="memberStatus">
                <option value="Available">Available</option>
                <option value="Busy">Busy</option>
                <option value="In a Meeting">In a Meeting</option>
                <option value="Away">Away</option>
                <option value="Offline">Offline</option>
            </select>

            <label for="memberNote">Status Note (Optional)</label>
            <input type="text" id="memberNote" placeholder="e.g., Deep work until 3 PM">

            <button class="btn-primary" onclick="addMember()">Add to Board</button>
        </div>

        <!-- Team Roster Panel -->
        <div class="card">
            <h2>Team Status Board</h2>
            <div id="teamList">
                <p class="empty-msg">Loading team...</p>
            </div>
        </div>
    </div>

    <script>
        const STATUSES = ["Available", "Busy", "In a Meeting", "Away", "Offline"];
        const teamList = document.getElementById("teamList");
        const summaryBar = document.getElementById("summaryBar");

        function statusClass(status) {
            return "dot-" + status.replace(/\s+/g, "-");
        }

        async function loadMembers() {
            const response = await fetch("/api/members");
            const members = await response.json();

            // Render summary counts
            const counts = { Available: 0, Busy: 0, "In a Meeting": 0, Away: 0, Offline: 0 };
            members.forEach(m => { if (counts[m.status] !== undefined) counts[m.status]++; });

            summaryBar.innerHTML = STATUSES.map(st => `
                <div class="pill">
                    <span class="dot ${statusClass(st)}"></span>
                    ${st}: ${counts[st]}
                </div>
            `).join("");

            if (members.length === 0) {
                teamList.innerHTML = '<p class="empty-msg">No team members added yet.</p>';
                return;
            }

            teamList.innerHTML = members.map(m => `
                <div class="member-row">
                    <div>
                        <div class="member-name">
                            <span class="dot ${statusClass(m.status)}"></span>
                            ${escapeHtml(m.name)}
                        </div>
                        <div class="member-role">${escapeHtml(m.role)} • Updated ${m.updated_at}</div>
                        ${m.status_note ? `<div class="member-note">"${escapeHtml(m.status_note)}"</div>` : ""}
                    </div>
                    <div class="member-actions">
                        <select class="status-select" onchange="changeStatus(${m.id}, this.value)">
                            ${STATUSES.map(st => `<option value="${st}" ${st === m.status ? "selected" : ""}>${st}</option>`).join("")}
                        </select>
                        <button class="btn-remove" title="Remove" onclick="removeMember(${m.id})">✕</button>
                    </div>
                </div>
            `).join("");
        }

        async function addMember() {
            const name = document.getElementById("memberName").value.trim();
            const role = document.getElementById("memberRole").value.trim();
            const status = document.getElementById("memberStatus").value;
            const status_note = document.getElementById("memberNote").value.trim();

            if (!name || !role) {
                alert("Please enter both name and role.");
                return;
            }

            const response = await fetch("/api/members", {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ name, role, status, status_note })
            });

            if (response.ok) {
                document.getElementById("memberName").value = "";
                document.getElementById("memberRole").value = "";
                document.getElementById("memberNote").value = "";
                loadMembers();
            }
        }

        async function changeStatus(id, newStatus) {
            await fetch(`/api/members/${id}`, {
                method: "PATCH",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({ status: newStatus })
            });
            loadMembers();
        }

        async function removeMember(id) {
            await fetch(`/api/members/${id}`, { method: "DELETE" });
            loadMembers();
        }

        function escapeHtml(text) {
            const div = document.createElement("div");
            div.textContent = text;
            return div.innerHTML;
        }

        loadMembers();
    </script>

</body>
</html>
