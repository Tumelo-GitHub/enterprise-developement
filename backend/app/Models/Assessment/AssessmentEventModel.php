<?php

namespace App\Models\Assessment;

use CodeIgniter\Model;

class AssessmentEventModel extends Model
{
    protected $table = 'assessment';
    protected $allowedFields =
        [
            'smme',
            'programme',
            'assessment_date',
            'related_assessments',
            'status',
            'scheduled_by',
            'scheduled_date',
            'bdsp_participant',
            'smme_participant',
            'generic_participant'
        ];
}