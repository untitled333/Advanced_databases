const API = {
  getAuthHeader() {
    const token = localStorage.getItem("authToken");
    return token ? { Authorization: "Basic " + token } : {};
  },

  getUser() {
    const raw = localStorage.getItem("currentUser");
    return raw ? JSON.parse(raw) : null;
  },

  getApartmentImage(id) {
    const photos = [
      "https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?auto=format&fit=crop&w=800&q=80",
      "https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?auto=format&fit=crop&w=800&q=80",
      "https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?auto=format&fit=crop&w=800&q=80",
      "https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=800&q=80",
      "https://images.unsplash.com/photo-1493809842364-78817add7ffb?auto=format&fit=crop&w=800&q=80",
      "https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?auto=format&fit=crop&w=800&q=80",
      "https://images.unsplash.com/photo-1518780664697-55e3ad937233?auto=format&fit=crop&w=800&q=80",
      "https://images.unsplash.com/photo-1505691938895-1758d7feb511?auto=format&fit=crop&w=800&q=80",
    ];
    return photos[(Number(id) || 0) % photos.length];
  },

  async login(login, password) {
    const token = btoa(`${login}:${password}`);
    const res = await fetch("/users/me", {
      headers: { Authorization: "Basic " + token },
    });

    if (!res.ok) {
      throw new Error("Invalid login or password");
    }

    const user = await res.json();
    localStorage.setItem("authToken", token);
    localStorage.setItem("currentUser", JSON.stringify(user));
    return user;
  },

  async register(login, password) {
    const res = await fetch("/users/register", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ login, password }),
    });

    if (!res.ok) {
      const err = await res.json().catch(() => ({}));
      throw new Error(err.detail || "Registration failed");
    }

    return res.json();
  },

  logout() {
    localStorage.removeItem("authToken");
    localStorage.removeItem("currentUser");
    window.location.href = "/index.html";
  },

  requireAuth() {
    if (!this.getUser()) {
      window.location.href = "/auth.html";
      return false;
    }
    return true;
  },

  async fetch(url, options = {}) {
    const headers = {
      "Content-Type": "application/json",
      ...this.getAuthHeader(),
      ...(options.headers || {}),
    };
    return fetch(url, { ...options, headers });
  },

  renderNavbar(activePage = "") {
    const container = document.getElementById("navbar-container");
    if (!container) return;

    const user = this.getUser();
    const isActive = (page) => (activePage === page ? "active fw-semibold" : "");

    container.innerHTML = `
      <nav class="navbar navbar-expand-lg bg-white border-bottom sticky-top">
        <div class="container">
          <a class="navbar-brand fs-4" href="/index.html">StayHub</a>
          <button class="navbar-toggler" type="button" data-bs-toggle="collapse" data-bs-target="#mainNav">
            <span class="navbar-toggler-icon"></span>
          </button>
          <div class="collapse navbar-collapse" id="mainNav">
            <ul class="navbar-nav me-auto mb-2 mb-lg-0">
              <li class="nav-item">
                <a class="nav-link ${isActive("index")}" href="/index.html">Search Apartments</a>
              </li>
              ${
                user
                  ? `
                <li class="nav-item">
                  <a class="nav-link ${isActive("bookings")}" href="/bookings.html">My Bookings</a>
                </li>
                <li class="nav-item">
                  <a class="nav-link ${isActive("add")}" href="/add-apartment.html">Add Apartment</a>
                </li>
              `
                  : ""
              }
            </ul>
            <div class="d-flex align-items-center gap-2">
              ${
                user
                  ? `
                <span class="badge bg-light text-dark border px-3 py-2">
                  ${user.login} (${user.role})
                </span>
                <button class="btn btn-outline-danger btn-sm" onclick="API.logout()">Log out</button>
              `
                  : `
                <a class="btn btn-brand btn-sm px-3" href="/auth.html">Log in / Register</a>
              `
              }
            </div>
          </div>
        </div>
      </nav>
    `;
  },
};