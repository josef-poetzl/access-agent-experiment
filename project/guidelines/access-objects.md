<!-- summary: Access objects may be edited as text; after the import, check the properties in Access.
     applies: creating or changing forms, reports, queries or other Access objects -->
# Access objects

- You may create and change forms, reports, queries and other Access objects as text files.
- After the import, read the properties you set from the object in Access and compare them with what you intended.
  Values in the text files can differ from the properties in Access, for example `BoundColumn` of a combo box.
- The exported text is not enough for this check, and `access_get_control` returns only that text.
