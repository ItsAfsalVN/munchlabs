import User from "../models/user.js";
import bcrypt from "bcrypt";
import dotenv from "dotenv";
import jwt from "jsonwebtoken";

dotenv.config();

// Create user function
export const createuser = async (req, res) => {
  const { username, email, password } = req.body;

  try {
    // Check if the user already exists
    let user = await User.findOne({ email });
    if (user) {
      return res
        .status(400)
        .json({ message: "User with this email already exists" });
    }

    // Check if the username is taken
    user = await User.findOne({ username });
    if (user) {
      return res.status(400).json({ message: "Username is already taken" });
    }

    // Using bcrypt to hash
    const hash = await bcrypt.hash(password, 10);

    user = new User({ username, email, password: hash });

    // Saving the created user
    await user.save();

    const token = jwt.sign({ email: email }, process.env.JWT_SECRET);
    res.status(201).json({ message: "User created successfully", token });
  } catch (error) {
    console.error("Error creating user:", error);
    res.status(500).json({ message: "Server error" });
  }
};

// Login user function
export const loginuser = async (req, res) => {
  const { email, password } = req.body;

  try {
    // Check if the user exists
    let user = await User.findOne({ email });
    if (!user) {
      return res.status(400).json({ message: "Email or password incorrect" });
    }

    // Checking if the current user password matches the hashed password in the db
    let isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) {
      return res.status(400).json({ message: "Email or password incorrect" });
    }

    // Setting and returning token
    let token = jwt.sign({ email }, process.env.JWT_SECRET);
    return res.status(200).json({ message: "Login successful", token });
  } catch (error) {
    console.log("Error logging in user:", error);
    res.status(500).json({ message: "Server error" });
  }
};
