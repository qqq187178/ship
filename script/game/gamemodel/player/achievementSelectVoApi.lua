achievementSelectVoApi={
	personAvts=nil,--个人成就
}

function achievementSelectVoApi:getCurCJInfo()
	local info=achievementVoApi:getCJData()
	if info.au~=-1 then
		local curCfg=armyUniformMedalCfg.medalList[info.au]
		local pic=self:getIcon(info.au)
		return curCfg,pic
	end
end

function achievementSelectVoApi:addEffSp(iconSp, mid)
	local cfg=armyUniformMedalCfg.medalList[mid]
	if cfg and cfg.efficiency then
		local isblend = true
		local blendInfo = {GL_SRC_ALPHA, GL_ONE}
		if cfg.efficiency >= 3 and cfg.efficiency <= 6 then
			isblend = false
		end 
		local effSp=G_addOneEff(iconSp, ccp(G_getW(iconSp)*0.5, G_getH(iconSp)*0.5), 11, "hzEff"..cfg.efficiency.."_", {anchorCcp=ccp(0.5,0.5), isOne=false, delay=0.1, isblend=isblend, blendInfo=blendInfo})
		return effSp
	end
end

function achievementSelectVoApi:getInfoByIdx(idx)
	local cfg=self:getCJList()[idx]
	local pic=self:getIcon(cfg.mid)
	return cfg,pic
end

-- 获取当前徽章属性，成就徽章特殊处理，属性一致
function achievementSelectVoApi:getHZInfo(mid)
	local cfg=armyUniformMedalCfg.medalList[mid]
	local pic=self:getIcon(cfg.mid)
	local name=cfg.name
	if cfg.type==1 then
		cfg=achievementVoApi:getMaxCfg()
	end
	return cfg,pic,name
end

function achievementSelectVoApi:getMidByIdx(idx)
	local cfg=self:getCJList()
	return cfg[idx] and cfg[idx].mid
end

function achievementSelectVoApi:getCJList()
	local cfgTb=armyUniformMedalCfg.medalList
	local info=achievementVoApi:getCJData().m
	local key=achievementVoApi:getCJData().au
	local tb={}
	for k,v in pairs(cfgTb) do
		if info[k] and info[k]==1 then
			table.insert(tb, v)
		end
	end

	local function sortFunc(a,b)
        if a and b and a.index and b.index then
            return a.index>b.index
        end
    end
    table.sort(tb,sortFunc)
	return tb
end

function achievementSelectVoApi:getIcon(mid)
	return "avt_img_"..mid..".png"
end

function achievementSelectVoApi:clear()
	self.personAvts=nil
end
