import { useState } from 'react';
import { useNavigate } from 'react-router-dom';

function LoginPage() {
  const navigate = useNavigate();
  const [form, setForm] = useState({
    email: 'admin@factoryflow.test',
    password: 'password',
  });

  const handleChange = (event) => {
    const { name, value } = event.target;
    setForm((currentForm) => ({ ...currentForm, [name]: value }));
  };

  const handleSubmit = (event) => {
    event.preventDefault();
    localStorage.setItem('factoryflow_dummy_token', 'dummy-token');
    navigate('/dashboard');
  };

  return (
    <div>
      <div className="mb-4">
        <p className="auth-eyebrow">Welcome back</p>
        <h1 className="auth-title">FactoryFlow WMS</h1>
        <p className="auth-subtitle">
          Sign in to manage raw materials, production batches, QC, inventory,
          and delivery operations.
        </p>
      </div>

      <form onSubmit={handleSubmit}>
        <div className="mb-3">
          <label className="form-label" htmlFor="email">
            Email
          </label>
          <input
            id="email"
            name="email"
            type="email"
            className="form-control"
            value={form.email}
            onChange={handleChange}
            placeholder="admin@factoryflow.test"
          />
        </div>

        <div className="mb-4">
          <label className="form-label" htmlFor="password">
            Password
          </label>
          <input
            id="password"
            name="password"
            type="password"
            className="form-control"
            value={form.password}
            onChange={handleChange}
            placeholder="password"
          />
        </div>

        <button type="submit" className="btn btn-primary w-100">
          Login to Dashboard
        </button>
      </form>
    </div>
  );
}

export default LoginPage;
