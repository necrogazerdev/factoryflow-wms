import { Outlet } from 'react-router-dom';

function AuthLayout() {
  return (
    <main className="auth-layout">
      <section className="auth-panel shadow-sm">
        <Outlet />
      </section>
    </main>
  );
}

export default AuthLayout;
