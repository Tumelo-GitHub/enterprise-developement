<?php

namespace App\Controllers;

use App\Controllers\BaseController;
use App\Models\AssessmentEventModel;

use CodeIgniter\HTTP\Response;
use CodeIgniter\HTTP\ResponseInterface;
use Exception;

class AssessmentEvent extends BaseController
{
    /**
     * Get all assessment events
     * @return Response
     */
    public function getAll()
    {
        $model = new AssessmentEventModel();


        try {
            $events = $model->findAll();

            if (!$events || count($events) == 0)
                return $this->response
                    ->setStatusCode(ResponseInterface::HTTP_NOT_FOUND)
                    ->setJSON([
                        'message' => 'No Events found'
                    ]);

            return $this->response
                ->setStatusCode(ResponseInterface::HTTP_OK)
                ->setJSON([
                    'message' => 'success',
                    'data' => $events
                ]);
        } catch (Exception $ex) {
            return $this->response
                ->setStatusCode(ResponseInterface::HTTP_INTERNAL_SERVER_ERROR)
                ->setJSON([
                    'message' => 'Error fetching events'
                ]);
        }




    }
}
