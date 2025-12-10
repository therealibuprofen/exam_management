/**
 * 图片工具函数
 * 统一处理图片URL，确保使用本地存储
 */

/**
 * 规范化图片URL
 * 如果URL是阿里云OSS格式，转换为本地格式
 * 如果URL已经是本地格式，直接返回
 * 如果URL为空或无效，返回默认占位符
 * 
 * @param {string} url - 图片URL
 * @returns {string} 规范化后的图片URL
 */
export function normalizeImageUrl(url) {
  if (!url || typeof url !== 'string') {
    console.warn('normalizeImageUrl: URL为空或不是字符串', url);
    return '';
  }

  // 去除首尾空格
  url = url.trim();

  // 如果已经是本地路径格式（/api/files/...），直接返回
  if (url.startsWith('/api/files/')) {
    console.log('normalizeImageUrl: 已经是本地路径格式', url);
    return url;
  }

  // 如果是完整的HTTP/HTTPS URL（可能是阿里云OSS），提取文件名
  if (url.startsWith('http://') || url.startsWith('https://')) {
    // 尝试从URL中提取文件名
    // 例如：https://kana-bucket.oss-cn-beijing.aliyuncs.com/file/imageNameuserId.png
    // 转换为：/api/files/imageNameuserId.png
    try {
      const urlObj = new URL(url);
      const pathname = urlObj.pathname;
      // 提取文件名（最后一个/之后的部分）
      const fileName = pathname.substring(pathname.lastIndexOf('/') + 1);
      if (fileName) {
        const normalized = '/api/files/' + fileName;
        console.log('normalizeImageUrl: 从HTTP URL提取文件名', url, '->', normalized);
        return normalized;
      }
    } catch (e) {
      console.warn('normalizeImageUrl: 无法解析URL:', url, e);
    }
  }

  // 如果URL以/开头但不是/api/files/，可能是相对路径，尝试转换为本地路径
  if (url.startsWith('/') && !url.startsWith('/api/files/')) {
    // 如果看起来像文件名，添加前缀
    if (url.includes('.png') || url.includes('.jpg') || url.includes('.jpeg')) {
      const normalized = '/api/files' + url;
      console.log('normalizeImageUrl: 添加本地路径前缀', url, '->', normalized);
      return normalized;
    }
  }

  // 如果都不匹配，直接返回原URL（可能是相对路径或其他格式）
  console.log('normalizeImageUrl: 返回原URL', url);
  return url;
}

/**
 * 获取图片的完整URL
 * 如果URL是相对路径，添加基础URL
 * 
 * @param {string} url - 图片URL
 * @param {string} baseUrl - 基础URL（可选，默认为空）
 * @returns {string} 完整的图片URL
 */
export function getImageFullUrl(url, baseUrl = '') {
  const normalizedUrl = normalizeImageUrl(url);
  
  if (!normalizedUrl) {
    return '';
  }

  // 如果已经是完整URL，直接返回
  if (normalizedUrl.startsWith('http://') || normalizedUrl.startsWith('https://')) {
    return normalizedUrl;
  }

  // 如果是相对路径，添加基础URL
  if (normalizedUrl.startsWith('/')) {
    return baseUrl + normalizedUrl;
  }

  return normalizedUrl;
}

/**
 * 检查图片URL是否有效
 * 
 * @param {string} url - 图片URL
 * @returns {boolean} 是否有效
 */
export function isValidImageUrl(url) {
  if (!url || typeof url !== 'string') {
    return false;
  }
  return url.length > 0;
}

/**
 * 获取默认图片URL
 * 
 * @returns {string} 默认图片URL
 */
export function getDefaultImageUrl() {
  return '/api/files/black.png'; // 默认黑色占位图
}

