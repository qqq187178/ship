TDMonsterVoApi = {
	
}

function TDMonsterVoApi:getMonster(cfg, posTb, parent, pathTb, childNum)
	local mSp=TDMonster:new()
	local mVo=TDMonsterVo:new()
	mVo:init(cfg, posTb, parent, pathTb, childNum)
	mSp:init(mVo)
	return mSp
end


function TDMonsterVoApi:getPicByImgId(imgId, r, isEffMonster)
	r=r==0 and 0 or math.floor(-1*r)
	if r<0 then
		r=360+r
	end
	local tr=45--间隔多少度
	local midR=tr*0.5 
	local rNum=self:getRid(r)

	local shipPic="m"..imgId.."_a"..rNum..".png"

	if isEffMonster==true then
		shipPic="m"..imgId.."_a"..rNum.."_1.png"
	end
	return shipPic,rNum
end

function TDMonsterVoApi:getRid(r)
	local tr=45--间隔多少度
	local midr=tr*0.5 
	if r>tr*8-midr or r<=tr*1-midr then
		return 0 --337.5-22.5
	elseif r>tr*1-midr and r<=tr*2-midr then
		return 1 --22.5-67.5
	elseif r>tr*2-midr and r<=tr*3-midr then
		return 2
	elseif r>tr*3-midr and r<=tr*4-midr then
		return 3
	elseif r>tr*4-midr and r<=tr*5-midr then
		return 4
	elseif r>tr*5-midr and r<=tr*6-midr then
		return 5
	elseif r>tr*6-midr and r<=tr*7-midr then
		return 6
	elseif r>tr*7-midr and r<=tr*8-midr then
		return 7
	end
end

