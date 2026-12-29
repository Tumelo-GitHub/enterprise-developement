<?php

namespace App\Models\Assessment;

use CodeIgniter\Model;

class AssessmentEventModel extends Model
{
    protected $table         = 'assessment_event';
    protected $primaryKey    = 'id';
    protected $allowedFields =
        [
            'smme',
            'programme',
            'assessment_date',
            'status',
            'scheduled_by',
            'scheduled_date'
        ];

    public function create($input)
    {
        $this->db->transStart();

        $id = $this->insert(array_intersect_key($input, array_flip($this->allowedFields)));

        if($id === false){
            $this->db->transComplete();
            return false;
        }

        $this->db->table('assessment_bdsp_participant')->insert([
            'assessment_id' => $id,
            'bdsp_emp'      => $input['bdsp_participant'],
        ]);

        foreach (array_unique($input['smme_participant'] ?? []) as $empId) {
            $this->db->table('assessment_smme_participant')
                ->insert(['assessment_id' => $id, 'smme_emp' => $empId]);
        }

        foreach ($input['generic_participant'] ?? [] as $person) {
            $this->db->table('assessment_generic_participant')->insert([
                'assessment_id' => $id,
                'full_name'     => $person['full_name'],
                'role'          => $person['role'],
            ]);
        }

        foreach (array_unique($input['related_assessments'] ?? []) as $relatedId) {
            $this->db->table('related_assessments')
                ->insert(['assessment_id' => $id, 'related_assessment' => $relatedId]);
        }

         $this->db->transComplete();
         return $id;
    }
}