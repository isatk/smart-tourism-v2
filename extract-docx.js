// Extract text from docx file
const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

// File path
const filePath = 'C:\\Users\\Administrator\\tourist-admin\\完善微信小程序智慧旅游综合服务平台项目可交付文档提示词---544aae2a-8c7a-434c-b479-709f1073c3ed.docx';
const extractDir = 'C:\\Users\\Administrator\\tourist-admin\\docx_temp';

// Extract docx (it's a zip file)
try {
  // Change extension to zip and extract
  const zipPath = path.join(path.dirname(filePath), 'prompt.zip');
  fs.copyFileSync(filePath, zipPath);

  // Use tar or similar to extract
  execSync(`powershell -Command "Expand-Archive -Path '${zipPath}' -DestinationPath '${extractDir}' -Force"`, { encoding: 'utf8' });

  // Read document.xml
  const xmlPath = path.join(extractDir, 'word', 'document.xml');
  let xmlContent = fs.readFileSync(xmlPath, 'utf8');

  // Remove XML tags and get text
  let text = xmlContent
    .replace(/<[^>]+>/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();

  console.log('=== Extracted Content ===');
  console.log(text.substring(0, 5000));

  // Save extracted text
  fs.writeFileSync('C:\\Users\\Administrator\\tourist-admin\\prompt_content.txt', text, 'utf8');
  console.log('\n\n=== Content saved to prompt_content.txt ===');

} catch (error) {
  console.error('Error:', error.message);
}
