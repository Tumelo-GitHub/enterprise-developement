<?php

namespace App\Models;

use CodeIgniter\Exceptions\RecordNotFoundException;
use CodeIgniter\Model;

class AssessmentEventModel extends Model
{
    protected $table = 'assessment';
    protected $allowedFields = [
        'smme',
        'programme',
        'assessment_date',
        'status',
        'scheduled_by',
    ];

    protected $created_at = 'created_at';

    public function getAllEvents()
    {
        $db = db_connect();
        $events = $this->db->query('SELECT * from smme')->getResultArray();

        return $events;
    }

    public function getEventById($id)
    {
        $event = $this
            ->asArray()
            ->where(['id' => $id])
            ->first();

        return $event;
    }

}