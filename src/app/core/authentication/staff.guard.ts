import { Injectable } from '@angular/core';
import { CanActivate, CanActivateChild, Router, UrlTree } from '@angular/router';
import { TokenService } from './token.service';

/** Where consultants land. They have no business pages here; timesheets live in a separate system. */
export const CONSULTANT_HOME = '/user/profile';

/**
 * Keeps consultants out of the business pages by sending them to their profile.
 * This is UX only. Data access is enforced by the backend.
 */
@Injectable({
  providedIn: 'root'
})
export class StaffGuard implements CanActivate, CanActivateChild {
  constructor(private router: Router, private token: TokenService) {}

  canActivate(): boolean | UrlTree {
    return this.token.isConsultant() ? this.router.parseUrl(CONSULTANT_HOME) : true;
  }

  canActivateChild(): boolean | UrlTree {
    return this.canActivate();
  }
}
