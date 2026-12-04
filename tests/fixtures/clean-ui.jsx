import React from 'react';

export function CleanCard({ title, onPress }) {
  return (
    <article className="card" aria-labelledby="card-title">
      <h2 id="card-title">{title}</h2>
      <button type="button" onClick={onPress} className="btn-primary">
        Xem chi tiết
      </button>
      <img src="/photo.webp" alt="Ảnh sản phẩm" width="400" height="300" loading="lazy" />
    </article>
  );
}
