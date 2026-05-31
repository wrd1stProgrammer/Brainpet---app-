require 'xcodeproj'
project_path = 'BrainLock.xcodeproj'
project = Xcodeproj::Project.open(project_path)
target = project.targets.find { |t| t.name == 'BrainLock' }

resources_group = project.main_group.find_subpath(File.join('BrainLock', 'Resources'), true)
file_ref = resources_group.new_reference('brainpet_onboarding1.mp4')

resources_build_phase = target.resources_build_phase
resources_build_phase.add_file_reference(file_ref)

project.save
