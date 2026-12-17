import router from 'dashboard/routes';

const BLOCKED_ROUTE_NAME =
  /^(billing_|captain_|copilot_|sla_|auditlogs?|custom_roles?)/;
const BLOCKED_PATH =
  /\/settings\/(billing|captain|copilot|sla|audit-logs|custom-roles)(\/|$)|\/(captain|copilot)(\/|$)|\/reports\/sla(\/|$)/;

export const isPaidRoute = route => {
  const name = route?.name ? String(route.name) : '';
  const path = route?.path || '';
  return BLOCKED_ROUTE_NAME.test(name) || BLOCKED_PATH.test(path);
};

export const installPaidRouteGuard = targetRouter => {
  targetRouter.beforeEach((to, _from, next) => {
    if (!isPaidRoute(to)) return next();

    const accountId = to.params?.accountId;
    if (accountId) {
      return next({ name: 'home', params: { accountId } });
    }
    return next();
  });
};

installPaidRouteGuard(router);
