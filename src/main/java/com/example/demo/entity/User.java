package com.example.demo.entity;

import org.springframework.format.annotation.DateTimeFormat;
import javax.validation.constraints.Min;
import javax.validation.constraints.NotNull;
import javax.validation.constraints.Size;

import java.util.Date;

public class User {
	
	private Integer id;
	@NotNull(message = "年龄不能为空")
	@Min(value = 1, message = "年龄必须大于0")
	private Integer age;
	@NotNull(message = "姓名不能为空")
	@Size(min = 2, max = 20, message = "姓名长度必须在2-20个字符之间")
	private String name;
	private String sex;
	@DateTimeFormat(pattern = "yyyy-MM-dd")
	private Date birthDate;
	private String imagePath;
	public User() {
		// TODO Auto-generated constructor stub
	}

	public User(Integer id, Integer age, String name, String sex, Date birthDate) {
		this.id = id;
		this.age = age;
		this.name = name;
		this.sex = sex;
		this.birthDate = birthDate;
	}

	// 新增带图片路径的构造方法
	public User(Integer id, Integer age, String name, String sex, Date birthDate, String imagePath) {
		this.id = id;
		this.age = age;
		this.name = name;
		this.sex = sex;
		this.birthDate = birthDate;
		this.imagePath = imagePath;
	}

	public Integer getId() {
		return id;
	}

	public void setId(Integer id) {
		this.id = id;
	}

	public Integer getAge() {
		return age;
	}

	public void setAge(Integer age) {
		this.age = age;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public Date getBirthDate() {
		return birthDate;
	}

	public void setBirthDate(Date birthDate) {
		this.birthDate = birthDate;
	}

	public String getSex() {
		return sex;
	}

	public void setSex(String sex) {
		this.sex = sex;
	}

	public String getImagePath() {
		return imagePath;
	}

	public void setImagePath(String imagePath) {
		this.imagePath = imagePath;
	}
}