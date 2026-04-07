GPPPARAMS = -m32 -fno-use-cxa-atexit -nostdlib -fno-builtin -fno-rtti -fno-exceptions -fno-leading-underscore# 32-bit mode, memory management related, no stdlib, no builtin, no runtime type id,no exceptions,no leading underscores for naming sections on the resulting .o file
ASPARAMS = --32
LDPARAMS = -m elf_i386

objects = loader.o gdt.o port.o kernel.o

%.o: %.cpp
	g++ ${GPPPARAMS} -o $@ -c $<

%.o: %.s
	as ${ASPARAMS} -o $@ $<

mykernel.bin:linker.ld ${objects}
	ld ${LDPARAMS} -T $< -o $@ ${objects} 

install: mykernel.bin
	sudo cp $< /boot/mykernel.bin

mykernel.iso:mykernel.bin
	mkdir iso
	mkdir iso/boot
	mkdir iso/boot/grub
	cp $< iso/boot
	echo 'set timeout=0' >> iso/boot/grub/grub.cfg
	echo 'set default=0' >> iso/boot/grub/grub.cfg
	echo '' >> iso/boot/grub/grub.cfg
	echo 'menuentry "My Operating System" {' >> iso/boot/grub/grub.cfg
	echo '	multiboot /boot/mykernel.bin' >> iso/boot/grub/grub.cfg
	echo '	boot' >> iso/boot/grub/grub.cfg
	echo '}' >> iso/boot/grub/grub.cfg
	grub-mkrescue --output=$@ iso
	rm -rf iso

run: mykernel.iso
	(killall VirtualBox && sleep 1) || true
	/mnt/d/VirtualBox/VBoxManage.exe startvm myos &

.PHONY: clean
clean:
	rm -f ${objects} mykernel.bin mykernel.iso