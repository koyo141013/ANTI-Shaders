const scene=document.querySelector('#scene');
document.querySelectorAll('[data-tone]').forEach(button=>button.addEventListener('click',()=>{
  scene.dataset.tone=button.dataset.tone;
  const image=scene.querySelector('img');
  image.src=button.dataset.tone==='night'?'assets/cloud-demo-night.png':'assets/cloud-demo.png';
  image.alt='ANTI 하늘·구름 코드의 '+(button.dataset.tone==='night'?'밤':'낮')+' 하늘 기술 미리보기 (게임 스크린샷 아님)';
  document.querySelectorAll('[data-tone]').forEach(item=>{item.classList.toggle('active',item===button);item.setAttribute('aria-pressed',String(item===button));});
}));
const presetNames={PERFORMANCE:'Performance',BALANCED:'Balanced',ULTRA:'Ultra'};
document.querySelectorAll('[data-quality]').forEach(button=>button.addEventListener('click',()=>{
  document.querySelectorAll('[data-quality]').forEach(item=>{item.classList.toggle('selected',item===button);item.setAttribute('aria-pressed',String(item===button));});
  document.querySelector('#quality-hint').textContent=`설치 후 셰이더 팩 설정의 프로필을 ${presetNames[button.dataset.quality]}로 선택하세요. 이 선택은 게임 설정을 직접 바꾸지 않습니다.`;
}));
