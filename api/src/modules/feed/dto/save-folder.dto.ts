import { Transform } from 'class-transformer';
import { IsString, Length, Matches } from 'class-validator';

export class SaveFolderDto {
  @Transform(({ value }: { value: unknown }) =>
    typeof value === 'string' ? value.trim() : value,
  )
  @IsString()
  @Length(1, 48)
  @Matches(/^[^\r\n]+$/)
  name!: string;
}
