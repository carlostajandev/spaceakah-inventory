import { UserEntity } from "./user.entity";

export abstract class UserRepository {
  abstract findByEmail(email: string): Promise<UserEntity | null>;
  abstract save(user: UserEntity): Promise<UserEntity>;
}
