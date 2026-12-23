<?php

namespace App\Models\BDSP;

use CodeIgniter\Model;
use Exception;

class BdspEmpModel extends Model
{
    protected $table = 'bdsp_emp';
    protected $allowedFields = [
        'company',
        'name',
        'surname',
        'position',
        'role',
        'cell_number',
        'email'
    ];

    public function findEmpById($id)
    {
        $smme = $this
            ->asArray()
            ->where(['id' => $id])
            ->first();

        if (!$smme) throw new Exception('Could not find Employee for specified ID');

        return $smme;
    }

    public function getAllEmp()
    {
        $data = db_connect()->table('bdsp_emp')
            ->select("id, CONCAT_WS(' ', name, surname) AS name")
            ->get()->getResultArray();

        return $data;
    }
}
