import os
import torch
import torch.nn as nn
import numpy as np
import logging
from tqdm import tqdm

from models.YeNet import Model
from utils.logger import logger_info
from utils.dataset import get_test_loader
from utils.dirs import mkdirs
from utils.terminal import MetricMonitor
import config as c

def test():
    device = torch.device("cuda:0" if torch.cuda.is_available() else "cpu")
    
    # Set test mode and directories
    c.mode = 'test'  # Ensure config is in test mode
    results_save_dir = os.path.join('results', 'YeNet')
    mkdirs(results_save_dir)

    logger_info('test', log_path=os.path.join(results_save_dir, 'test.log'))
    logger = logging.getLogger('test')
    logger.info('#' * 50)
    logger.info('Testing YeNet model')
    logger.info('Test data dir: {:s}'.format(c.test_data_dir))
    
    # Load model
    model = Model().to(device)
    checkpoint_path = os.path.join('checkpoints', 'YeNet', 'checkpoint_098.pt')
    model.load_state_dict(torch.load(checkpoint_path, map_location=device))
    model.eval()

    # Load test data
    test_loader = get_test_loader(c.test_data_dir, c.test_batch_size)

    # Start testing
    with torch.no_grad():
        val_accuracy = []
        metric_monitor = MetricMonitor(float_precision=4)
        stream = tqdm(test_loader)

        for batch_idx, (inputs, labels) in enumerate(stream):
            inputs = inputs.to(device, dtype=torch.float)
            labels = labels.to(device, dtype=torch.long)

            outputs = model(inputs)
            prediction = outputs.data.max(1)[1]
            accuracy = (prediction.eq(labels.data).sum() * 100.0 / (labels.size()[0]))
            val_accuracy.append(accuracy.item())

            metric_monitor.update("ACC", accuracy)
            stream.set_description(f"Testing.  {metric_monitor}")

        val_acc_avg = np.mean(np.array(val_accuracy))
        logger.info('Testing completed. AVG_ACC: {:.4f}'.format(val_acc_avg))
        print(f"Test Accuracy (Average): {val_acc_avg:.2f}%")

if __name__ == '__main__':
    import multiprocessing
    multiprocessing.freeze_support()
    test()
