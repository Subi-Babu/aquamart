import { initializeApp } from "https://www.gstatic.com/firebasejs/11.4.0/firebase-app.js";
import {
  getFirestore,
  collection,
  doc,
  updateDoc,
  onSnapshot,
} from "https://www.gstatic.com/firebasejs/11.4.0/firebase-firestore.js";

const firebaseConfig = {
  apiKey: "AIzaSyCf7tBR37CuzBdrxP8M_RoAt19R_r4xlCo",
  authDomain: "aquamart-8d751.firebaseapp.com",
  projectId: "aquamart-8d751",
  storageBucket: "aquamart-8d751.firebasestorage.app",
  messagingSenderId: "285897219328",
  appId: "1:285897219328:android:5b9ed79b85094f5d7727e5",
};

const app = initializeApp(firebaseConfig);
const db = getFirestore(app);

let orders = [];
let dealers = [];
let services = [];
let products = [];
let activeTab = "orders";
let searchQuery = "";

const tabTitles = {
  orders: [
    "Live Orders",
    "Customer retail & Dealer bulk orders updating automatically in real time",
  ],
  dealers: [
    "Dealer Approvals",
    "Approve or reject wholesale dealer accounts — mobile app unlocks live",
  ],
  services: [
    "Service Desk",
    "Assign technicians and update RO installation / AMC / repair status",
  ],
  catalog: [
    "Product Catalog",
    "Live Firestore inventory synced across Customer & Dealer sections",
  ],
};

function showToast(message) {
  const el = document.getElementById("toast");
  el.textContent = message;
  el.classList.add("show");
  setTimeout(() => el.classList.remove("show"), 2600);
}

function escapeHtml(str) {
  return String(str ?? "")
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

function formatInr(amount) {
  return "₹" + Number(amount || 0).toLocaleString("en-IN", { maximumFractionDigits: 0 });
}

document.querySelectorAll(".nav-btn").forEach((btn) => {
  btn.addEventListener("click", () => {
    activeTab = btn.dataset.tab;
    document.querySelectorAll(".nav-btn").forEach((b) => b.classList.remove("active"));
    btn.classList.add("active");
    document.querySelectorAll(".tab-panel").forEach((p) => p.classList.remove("active"));
    document.getElementById(`tab-${activeTab}`).classList.add("active");
    const [title, sub] = tabTitles[activeTab];
    document.getElementById("page-title").textContent = title;
    document.getElementById("page-subtitle").textContent = sub;
  });
});

document.getElementById("search-input").addEventListener("input", (e) => {
  searchQuery = e.target.value.trim().toLowerCase();
  renderAll();
});

function renderKpis() {
  const revenue = orders.reduce((s, o) => s + Number(o.totalAmount || 0), 0);
  const pendingDealers = dealers.filter((d) => d.dealerStatus === "pending").length;
  const openTickets = services.filter((s) => s.status !== "Completed" && s.status !== "Cancelled").length;

  document.getElementById("kpi-revenue").textContent = formatInr(revenue);
  document.getElementById("kpi-orders").textContent = orders.length;
  document.getElementById("kpi-dealers").textContent = pendingDealers;
  document.getElementById("kpi-services").textContent = openTickets;

  document.getElementById("count-orders").textContent = orders.length;
  document.getElementById("count-pending-dealers").textContent = pendingDealers;
  document.getElementById("count-services").textContent = services.length;
  document.getElementById("count-products").textContent = products.length;
}

function renderOrders() {
  const tbody = document.getElementById("orders-body");
  const filtered = orders.filter((o) => {
    if (!searchQuery) return true;
    const blob = `${o.id} ${o.userName} ${o.businessName || ""} ${o.userEmail} ${o.deliveryAddress}`.toLowerCase();
    return blob.includes(searchQuery);
  });

  if (!filtered.length) {
    tbody.innerHTML = `<tr><td colspan="8" class="muted">No orders synced yet. Place an order in the Flutter app to see it appear live!</td></tr>`;
    return;
  }

  tbody.innerHTML = filtered
    .map((o) => {
      const itemsHtml = (o.items || [])
        .map((i) => `${i.quantity}× ${escapeHtml(i.name)}`)
        .join("<br/>");
      const isBulk = o.orderType === "dealer_bulk";
      const statuses = ["Placed", "Confirmed", "Dispatched", "Delivered"];
      const options = statuses
        .map((st) => `<option value="${st}" ${o.status === st ? "selected" : ""}>${st}</option>`)
        .join("");

      return `
        <tr>
          <td><strong>${escapeHtml(o.id)}</strong><div class="muted">${new Date(o.createdAt || Date.now()).toLocaleString()}</div></td>
          <td><strong>${escapeHtml(o.businessName || o.userName)}</strong><div class="muted">${escapeHtml(o.userEmail)}</div></td>
          <td><span class="tag ${isBulk ? "dealer" : "customer"}">${isBulk ? "DEALER BULK" : "CUSTOMER"}</span></td>
          <td>${itemsHtml || "-"}</td>
          <td><strong>${formatInr(o.totalAmount)}</strong></td>
          <td><div>${escapeHtml(o.paymentMethod || "Razorpay Test")}</div><div class="muted">${escapeHtml(o.paymentId)}</div></td>
          <td>${escapeHtml(o.deliveryAddress)}</td>
          <td>
            <select data-order-id="${escapeHtml(o.id)}" class="order-status-select">
              ${options}
            </select>
          </td>
        </tr>
      `;
    })
    .join("");

  tbody.querySelectorAll(".order-status-select").forEach((sel) => {
    sel.addEventListener("change", async (e) => {
      const id = e.target.dataset.orderId;
      const status = e.target.value;
      await updateDoc(doc(db, "orders", id), { status });
      showToast(`Order ${id} updated to ${status}`);
    });
  });
}

function renderDealers() {
  const grid = document.getElementById("dealers-grid");
  const filtered = dealers.filter((d) => {
    if (!searchQuery) return true;
    const blob = `${d.name} ${d.businessName || ""} ${d.gstNumber || ""} ${d.city || ""} ${d.email}`.toLowerCase();
    return blob.includes(searchQuery);
  });

  if (!filtered.length) {
    grid.innerHTML = `<div class="entity-card"><p class="muted">No dealer accounts registered yet.</p></div>`;
    return;
  }

  grid.innerHTML = filtered
    .map((d) => {
      const status = d.dealerStatus || "pending";
      return `
        <div class="entity-card">
          <div style="display:flex;justify-content:space-between;align-items:center;gap:8px;">
            <strong>${escapeHtml(d.businessName || d.name)}</strong>
            <span class="tag ${status}">${status.toUpperCase()}</span>
          </div>
          <div class="muted">Contact: ${escapeHtml(d.name)} · ${escapeHtml(d.phone)}</div>
          <div class="muted">Email: ${escapeHtml(d.email)}</div>
          <div class="muted">GSTIN: <strong>${escapeHtml(d.gstNumber || "N/A")}</strong> · City: ${escapeHtml(d.city || "India")}</div>
          <div class="btn-row">
            <button class="btn approve" data-dealer-action="approved" data-uid="${escapeHtml(d.uid)}">Approve</button>
            <button class="btn reject" data-dealer-action="rejected" data-uid="${escapeHtml(d.uid)}">Reject</button>
          </div>
        </div>
      `;
    })
    .join("");

  grid.querySelectorAll("[data-dealer-action]").forEach((btn) => {
    btn.addEventListener("click", async () => {
      const uid = btn.dataset.uid;
      const dealerStatus = btn.dataset.dealerAction;
      await updateDoc(doc(db, "users", uid), { dealerStatus });
      showToast(`Dealer ${dealerStatus.toUpperCase()} — synced live!`);
    });
  });
}

function renderServices() {
  const tbody = document.getElementById("services-body");
  const filtered = services.filter((s) => {
    if (!searchQuery) return true;
    return `${s.id} ${s.userName} ${s.serviceType} ${s.purifierModel}`.toLowerCase().includes(searchQuery);
  });

  if (!filtered.length) {
    tbody.innerHTML = `<tr><td colspan="7" class="muted">No service bookings yet.</td></tr>`;
    return;
  }

  tbody.innerHTML = filtered
    .map((s) => {
      const statuses = ["Requested", "Assigned", "Completed", "Cancelled"];
      const options = statuses
        .map((st) => `<option value="${st}" ${s.status === st ? "selected" : ""}>${st}</option>`)
        .join("");

      return `
        <tr>
          <td><strong>${escapeHtml(s.id)}</strong></td>
          <td><strong>${escapeHtml(s.userName)}</strong><div class="muted">${escapeHtml(s.userPhone)}</div></td>
          <td><span class="tag customer">${escapeHtml(s.serviceType)}</span></td>
          <td>${escapeHtml(s.purifierModel)}<div class="muted">${escapeHtml(s.issueNotes)}</div></td>
          <td><div>${escapeHtml(s.preferredDate)} · ${escapeHtml(s.preferredSlot)}</div><div class="muted">${escapeHtml(s.address)}</div></td>
          <td>
            <input class="tech-input" data-srv-tech="${escapeHtml(s.id)}" value="${escapeHtml(s.technicianName || "")}" placeholder="Assign tech..." />
          </td>
          <td>
            <select class="srv-status-select" data-srv-id="${escapeHtml(s.id)}">
              ${options}
            </select>
          </td>
        </tr>
      `;
    })
    .join("");

  tbody.querySelectorAll(".srv-status-select").forEach((sel) => {
    sel.addEventListener("change", async (e) => {
      const id = e.target.dataset.srvId;
      await updateDoc(doc(db, "service_bookings", id), { status: e.target.value });
      showToast(`Service ticket ${id} → ${e.target.value}`);
    });
  });

  tbody.querySelectorAll(".tech-input").forEach((input) => {
    input.addEventListener("change", async (e) => {
      const id = e.target.dataset.srvTech;
      await updateDoc(doc(db, "service_bookings", id), {
        technicianName: e.target.value.trim(),
        status: "Assigned",
      });
      showToast(`Technician assigned to ${id}`);
    });
  });
}

function renderCatalog() {
  const grid = document.getElementById("catalog-grid");
  const filtered = products.filter((p) => {
    if (!searchQuery) return true;
    return `${p.name} ${p.sku} ${p.category}`.toLowerCase().includes(searchQuery);
  });

  if (!filtered.length) {
    grid.innerHTML = `<div class="entity-card"><p class="muted">Catalog seeds automatically when the Flutter app launches.</p></div>`;
    return;
  }

  grid.innerHTML = filtered
    .map(
      (p) => `
      <div class="entity-card">
        <div style="display:flex;justify-content:space-between;align-items:center;">
          <span class="tag customer">${escapeHtml(p.category)}</span>
          <span class="muted">${escapeHtml(p.sku)}</span>
        </div>
        <strong>${escapeHtml(p.name)}</strong>
        <div style="display:flex;justify-content:space-between;">
          <span>Retail: <strong>${formatInr(p.retailPrice)}</strong></span>
          <span style="color:var(--emerald);">Wholesale: <strong>${formatInr(p.wholesalePrice)}</strong></span>
        </div>
        <div class="muted">MOQ: ${p.moq} units · Stock: ${p.stock}</div>
      </div>
    `
    )
    .join("");
}

function renderAll() {
  renderKpis();
  renderOrders();
  renderDealers();
  renderServices();
  renderCatalog();
}

function startListeners() {
  const syncLabel = document.getElementById("sync-label");

  onSnapshot(
    collection(db, "orders"),
    (snap) => {
      orders = snap.docs
        .map((d) => ({ id: d.id, ...d.data() }))
        .sort((a, b) => new Date(b.createdAt || 0) - new Date(a.createdAt || 0));
      syncLabel.textContent = "Live Firestore Sync Active";
      renderAll();
    },
    (err) => {
      syncLabel.textContent = "Firestore Error: " + err.code;
    }
  );

  onSnapshot(collection(db, "users"), (snap) => {
    dealers = snap.docs
      .map((d) => ({ uid: d.id, ...d.data() }))
      .filter((u) => (u.role || "").toLowerCase() === "dealer");
    renderAll();
  });

  onSnapshot(collection(db, "service_bookings"), (snap) => {
    services = snap.docs
      .map((d) => ({ id: d.id, ...d.data() }))
      .sort((a, b) => new Date(b.createdAt || 0) - new Date(a.createdAt || 0));
    renderAll();
  });

  onSnapshot(collection(db, "products"), (snap) => {
    products = snap.docs.map((d) => ({ id: d.id, ...d.data() }));
    renderAll();
  });
}

startListeners();
