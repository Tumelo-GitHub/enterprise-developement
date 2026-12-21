<?php

namespace App\Controllers;

use App\Controllers\BaseController;
use App\Models\AssessmentEventModel;

use CodeIgniter\HTTP\Response;
use CodeIgniter\HTTP\ResponseInterface;
use Exception;

class AssessmentEvent extends BaseController
{
    public function getAll()
    {
        $model = new AssessmentEventModel();


        try {
            $events = $model->findAll();

            if (!$events)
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

    public function getEventById($id)
    {
        $model = new AssessmentEventModel();

        try {
            $event = $model->find($id);

            if (!$event)
                return $this->response
                    ->setStatusCode(ResponseInterface::HTTP_NOT_FOUND)
                    ->setJSON([
                        'message' => 'No event found'
                    ]);

            return $this->response
                ->setStatusCode(ResponseInterface::HTTP_OK)
                ->setJSON([
                    'message' => 'success',
                    'data' => $event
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
