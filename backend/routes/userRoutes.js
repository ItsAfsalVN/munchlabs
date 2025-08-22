import express from "express";
import { createuser, loginuser } from "../controllers/userController.js";

const router = express.Router();

router.post("/register", createuser);
router.post("/login", loginuser);

export default router;
