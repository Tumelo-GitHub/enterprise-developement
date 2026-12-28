<?php

namespace App\Enums\Assessment;

enum AssessmentEventStatus: string
{
    case Postponed = 'Postponed';
    case Completed = 'Completed';
    case Scheduled = 'Scheduled';
    case Cancelled = 'Cancelled';
    case Requested = 'Requested';
}