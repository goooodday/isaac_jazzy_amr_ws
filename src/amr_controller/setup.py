from setuptools import find_packages, setup

package_name = 'amr_controller'

setup(
    name=package_name,
    version='0.0.0',
    packages=find_packages(exclude=['test']),
    data_files=[
        ('share/' + package_name, ['package.xml']),
    ],
    install_requires=['setuptools'],
    zip_safe=True,
    maintainer='rosbox',
    maintainer_email='rosbox@example.com',
    description='AMR (Autonomous Mobile Robot) joystick teleoperation controller for Isaac Sim',
    license='BSD-3-Clause',
    extras_require={
        'test': [
            'pytest',
        ],
    },
    entry_points={
        'console_scripts': [
            'amr_control_510 = amr_controller.amr_control_510:main',
        ],
    },
)
