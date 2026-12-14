ExecuteAFile (PATH_TO_CURRENT_BF + "TestTools.ibf");
return runATest ();


function getTestName () {
  return "DataSet";
}		


function runTest () {
	ASSERTION_BEHAVIOR = 1; /* print warning to console and go to the end of the execution list */
	testResult = TRUE;
  

  //---------------------------------------------------------------------------------------------------------
  // SIMPLE FUNCTIONALITY
  //---------------------------------------------------------------------------------------------------------
  // Test that DataSet can load the supported filetypes without errors (correctness of the loaded files is tested in the DataSetFilter.bf test)  
  DataSet cd2nex = ReadDataFile (PATH_TO_CURRENT_BF + '/../../data/CD2.nex');
  DataSet 2fas = ReadDataFile (PATH_TO_CURRENT_BF  + '/../../data/2.fas');
  DataSet cd2Phylip = ReadDataFile(PATH_TO_CURRENT_BF  + '/../../data/CD2.phylip');
  
  // ';' comment lines (and blank lines among them) before the first FASTA record are skipped
  DataSet fas_plain = ReadDataFile (PATH_TO_CURRENT_BF  + '/../../data/2.fas');
  DataSet fas_comments = ReadDataFile (PATH_TO_CURRENT_BF  + '/../../data/2_leading_comments.fas');
  DataSetFilter fas_filter = CreateFilter (fas_plain, 1);
  DataSetFilter fas_comments_filter = CreateFilter (fas_comments, 1);
  Export (fas_string, fas_filter);
  Export (fas_comments_string, fas_comments_filter);
  assert (fas_comments.species == fas_plain.species && fas_comments.sites == fas_plain.sites && fas_comments_string == fas_string, "Failed to skip leading ';' comment lines in a FASTA file");

  DataSet from_string_comments = ReadFromString (";~schemaVersion: '2.1'\n;~taxon:\n\n>a\nACGT\n>b\nACGA\n");
  assert (from_string_comments.species == 2 && from_string_comments.sites == 4, "Failed to skip leading ';' comment lines in a FASTA string");
  GetString (from_string_comments_name, from_string_comments, 0);
  assert (from_string_comments_name == "a", "Wrong first sequence name after leading ';' comment lines");

  

  //---------------------------------------------------------------------------------------------------------
  // ERROR HANDLING
  //---------------------------------------------------------------------------------------------------------
  list1 = {'key1':'val1', 'key2':'val2'};
  matrix1 = {{0.3,0.4}};
  Topology T1 = ((1,4),(3,4),5);
  Tree TT1 = ((1,2),(3,4),5);

  assert (runCommandWithSoftErrors ('DataSet list_ds = ReadFromString(list1);', "The format of the sequence file has not been recognized and may be invalid"), "Failed error checking for trying to create a data set with ReadFromString(list)");
  assert (runCommandWithSoftErrors ('DataSet list_ds = ReadFromString(matrix1);', "The format of the sequence file has not been recognized and may be invalid"), "Failed error checking for trying to create a data set with ReadFromString(matrix)");
  assert (runCommandWithSoftErrors ('DataSet list_ds = ReadFromString(T1);', "The format of the sequence file has not been recognized and may be invalid"), "Failed error checking for trying to create a data set with ReadFromString(topology)");
  assert (runCommandWithSoftErrors ('DataSet list_ds = ReadFromString(TT1);', "The format of the sequence file has not been recognized and may be invalid"), "Failed error checking for trying to create a data set with ReadFromString(tree)");
  

  assert (runCommandWithSoftErrors ("DataSet thisIsntAValidFilePath = ReadDataFile('./ThisFileDoesNotExist.txt');", "Could not find source dataset file"), "Failed error checking for trying to create a data set with ReadDataFile with an invalid path");

  assert (runCommandWithSoftErrors ("DataSet thisFileIsntInAValidFormat = ReadDataFile(PATH_TO_CURRENT_BF + '/assert.bf');", "The format of the sequence file has not been recognized and may be invalid"), "Failed error checking for trying to create a data set with ReadDataFile with a file in an invalid format");
  assert (runCommandWithSoftErrors ("DataSet newickFile = ReadDataFile (PATH_TO_CURRENT_BF + '/../../data/CD2.newick');", "The format of the sequence file has not been recognized and may be invalid"), "Failed error checking for trying to create a data set with ReadDataFile with a file file containing a newick string but no sequences");
  
  testResult = 1;

  return testResult;
}
