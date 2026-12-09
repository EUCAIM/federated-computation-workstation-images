# federated-computation-workstation-images

In this repository you can find the sources to build the the desktop image (and its parent Ubuntu Python too) customized for the Federated Computation Central Service.
It also contains the Helm chart necessary to deploy said image on k8s.

Based on images found at [https://github.com/EUCAIM/upv-node-workstation-images](https://github.com/EUCAIM/upv-node-workstation-images).

### Build, test and push
After some change in any of the images, please open the script file (`build.py`) 
and increase the version in the variables defined at the beginning.  
You should also increase the version of the images that are based on the changed image.  
These are the dependencies of images:
```
 - ubuntu-python --> ubuntu-python-desktop
```

Then simply run the script:
```
python build.py
```
You will be interactively asked to select which image to build, if you want to test, upload, etc.