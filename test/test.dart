
void main() {
  printName(std1.name);
  print(std1);

}

void printName(name){
  print(name);
}

class Students{

  String name = '';
  String course = '' ;
  String affliation = '' ;

  Students(String name, String course, String affliation ){
    this.affliation = affliation;
    this.name = name;
    this.course = course;
  }

}

class FormStudent extends Students{
  FormStudent(super.name, super.course, super.affliation);

  void publish(){
    print(name);
  }

}

Students std1 = Students('Ama', 'Engineering', 'COE4');
FormStudent formStudent = FormStudent('Kofi', 'Business', 'BE4');