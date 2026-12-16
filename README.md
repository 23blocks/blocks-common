# blocks_common

Shared platform code for 23blocks blocks. Private. Replaces copied
files that drifted across API repos.

Modules in 0.1.0: Pagination, PayloadNormalizer, ParamFilter,
Errors, Encryption (require 'blocks_common/encryption', needs
activesupport in the host app).

Config stays in each block. Code lives here. One version everywhere.
