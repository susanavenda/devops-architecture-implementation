package com.susanavenda.demo;

import com.tngtech.archunit.core.domain.JavaClasses;
import com.tngtech.archunit.core.importer.ClassFileImporter;
import com.tngtech.archunit.lang.ArchRule;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;

import static com.tngtech.archunit.lang.syntax.ArchRuleDefinition.noClasses;
import static com.tngtech.archunit.library.dependencies.SlicesRuleDefinition.slices;

class ArchitectureTest {

    private static JavaClasses classes;

    @BeforeAll
    static void setup() {
        classes = new ClassFileImporter().importPackages("com.susanavenda.demo");
    }

    @Test
    void noCyclicDependencies() {
        slices()
                .matching("com.susanavenda.demo.(*)")
                .should()
                .beFreeOfCycles()
                .check(classes);
    }

    @Test
    void controllersResideInControllerPackage() {
        ArchRule rule = noClasses()
                .that().haveSimpleNameEndingWith("Controller")
                .should().resideOutsideOfPackage("..controller..")
                .allowEmptyShould(true);
        rule.check(classes);
    }

}
