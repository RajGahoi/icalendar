To get help and see descriptions of the ``make`` commands, use the following command.

..  code-block:: shell

    make help

Alternatively, the :file:`Makefile` file at the root of the repository contains all available commands.

In the :file:`Makefile`, all commands that call the ``.venv`` target will create a Python virtual environment and install requirements.
These same commands support the variable ``PYTHON_VERSION`` that you can set to install a specific version of Python that is not the latest version supported by icalendar, which is also the default.
For example, the following command will initialize a development environment using Python 3.12.

..  code-block:: shell

    make init PYTHON_VERSION=3.12
