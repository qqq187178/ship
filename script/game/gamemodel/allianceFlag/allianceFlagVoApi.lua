allianceFlagVoApi=
{
 	particles = {"LM-BAOJIAN.plist","LM-HUA.plist","LM-YANJING.plist","LM-GONGJIAN.plist",nil,nil,nil,"LM-SHUANGYAN.plist","LM-YEZI.plist","LM-JUANLONG.plist","LM-LONG.plist","LM-DUN-01.plist","LM-DUN-02.plist"},

	flagType = {1,0,1,0}, --type:1旗子类型 2旗子颜色 3图表类型 4 图标颜色
	tmpFlagType = {1,0,1,0},

	uiFlag = nil,
	uiIcon = nil,
	uiFlagTypeSlider = nil,
	uiIconTypeSlider = nil,
	uiDiamond = nil,
	uiFree = nil,
	uiTextTip = nil,
	isTextTipHide = false,

	uiFlagAtAllianceInfo = nil,
	uiIconAtAllianceInfo = nil,

	firstSetFlag = false,
}

function allianceFlagVoApi:getDefaultFlag(allianceName)
	if allianceName==nil then
		allianceName = ""
	end
	local retTb = {}
	-- 如果后端返回的logo是空table，则需要前端自己初始化，使用军团名对旗帜数量取余
	local nameLen = string.len(allianceName)
	nameLen = nameLen<1 and 1 or nameLen
	local flagTypeNum = 0
	for k,v in pairs(allianceFlagCfg.list) do
		flagTypeNum = SizeOfTable(v)
		flagTypeNum = nameLen%flagTypeNum
		flagTypeNum = flagTypeNum<1 and 1 or flagTypeNum
		table.insert(retTb,flagTypeNum)
	end
	return retTb
end

function allianceFlagVoApi:initWithData(sData)
	allianceFlagVo:initWithData(sData)
	if(allianceFlagVo.data~=nil and SizeOfTable(allianceFlagVo.data)>0)then
		self.flagType = G_clone(allianceFlagVo.data)
		self.tmpFlagType = G_clone(allianceFlagVo.data)
		self.firstSetFlag = false
	else
		if allianceVoApi:getSelfAlliance() and allianceVoApi:getSelfAlliance().name then
			local flagTb = self:getDefaultFlag(allianceVoApi:getSelfAlliance().name)
			self.flagType = G_clone(flagTb)
			self.tmpFlagType = G_clone(flagTb)
			self.firstSetFlag = true
		end
	end
end

function allianceFlagVoApi:setUIObj(flag,icon,flagTypeSlider,iconTypeSlider,uiDiamond)
	self.uiFlag = flag
	self.uiIcon = icon
	self.uiFlagTypeSlider = flagTypeSlider 
	self.uiIconTypeSlider = iconTypeSlider
	self.uiDiamond = uiDiamond
end

function allianceFlagVoApi:hideTextTip()
	if(self.uiTextTip~=nil)then
		self.uiTextTip:setVisible(false)
		self.uiTextTip:stopAllActions()
		self.isTextTipHide=true
	end
end

function allianceFlagVoApi:isTextTipNeedHide()
	return self.isTextTipHide
end

function allianceFlagVoApi:setUI(type,index)
	self.tmpFlagType[type] = index
	if(type==1)then
		self.uiFlag:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(allianceFlagCfg.list[1][index].pic))
	elseif(type==2)then
		self.uiFlag:setColor(ccc3(allianceFlagCfg.list[2][index].col[1],allianceFlagCfg.list[2][index].col[2],allianceFlagCfg.list[2][index].col[3]))--self.flagColor[index])
		self.uiFlagTypeSlider:setColor(ccc3(allianceFlagCfg.list[2][index].col[1],allianceFlagCfg.list[2][index].col[2],allianceFlagCfg.list[2][index].col[3]))
	elseif(type==3)then
		self.uiIcon:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(allianceFlagCfg.list[3][index].pic))
		self:addParticle(index,self.uiIcon)
	elseif(type==4)then
		self.uiIcon:setColor(ccc3(allianceFlagCfg.list[4][index].col[1],allianceFlagCfg.list[4][index].col[2],allianceFlagCfg.list[4][index].col[3]))
		self.uiIcon:setOpacity(255*0.75)
		self.uiIconTypeSlider:setColor(ccc3(allianceFlagCfg.list[4][index].col[1],allianceFlagCfg.list[4][index].col[2],allianceFlagCfg.list[4][index].col[3]))
	end

	if(allianceVoApi:isHasAlliance() and self:isFirstSetFlag()==false)then
		self:setDiamondHide()
	end
end

function allianceFlagVoApi:addParticle(index,icon)
	-- icon:removeAllChildrenWithCleanup(true)
	-- if(self.particles[index]~=nil)then
	-- 	local particle = CCParticleSystemQuad:create("newImage/allianceFlag/"..self.particles[index])
	--     particle:setPositionType(kCCPositionTypeGrouped)
	--     particle:setPosition(icon:getContentSize().width/2,icon:getContentSize().height/2)
	--     icon:addChild(particle,3)
	--     particle:resetSystem()

	--     if(index==3)then -- 骷髅
	--     	particle:setPosition(particle:getPositionX()-10,particle:getPositionY())

	--     	local particle1 = CCParticleSystemQuad:create("newImage/allianceFlag/"..self.particles[index])
	-- 	    particle1:setPositionType(kCCPositionTypeGrouped)
	-- 	    particle1:setScaleX(-1)
	-- 	    particle1:setPosition(icon:getContentSize().width/2+15,icon:getContentSize().height/2)
	-- 	    icon:addChild(particle1,3)
	-- 	    particle1:resetSystem()
	-- 	elseif(index==10)then -- 卷龙
	--     	particle:setScale(0.8)
	--     	particle:setPosition(particle:getPositionX()+5,particle:getPositionY()-12)
	--     elseif(index==12)then -- 盾与十字架
	--     	particle:setPosition(particle:getPositionX(),particle:getPositionY()+2)

	--     	local particle1 = CCParticleSystemQuad:create("newImage/allianceFlag/"..self.particles[index+1])
	-- 	    particle1:setPositionType(kCCPositionTypeGrouped)
	-- 	    particle1:setPosition(icon:getContentSize().width/2-1,icon:getContentSize().height/2)
	-- 	    icon:addChild(particle1,3)
	-- 	    particle1:resetSystem()
	--     end
	-- end
end

function allianceFlagVoApi:isFlagChange()
	local isChange = false
	for i=1,4 do
		if(self.tmpFlagType[i]~=self.flagType[i])then
			isChange = true
			break
		end
	end
	return isChange
end

function allianceFlagVoApi:setDiamondHide()
	local isHideDiamond = true
	for i=1,4 do
		if(self.tmpFlagType[i]~=self.flagType[i])then
			isHideDiamond = false
			break
		end
	end

	if(isHideDiamond)then
		self.uiDiamond:setVisible(false)
	else
		self.uiDiamond:setVisible(true)
	end
end

function allianceFlagVoApi:setUIObjAtAllianceInfo(flag,icon,tip)
	self.uiFlagAtAllianceInfo = flag
	self.uiIconAtAllianceInfo = icon
	if(tip~=nil)then
		self.uiTextTip = tip
	end
end

function allianceFlagVoApi:setUIAtAllianceInfo()
	-- for i,v in ipairs(self.tmpFlagType) do
	-- 	self.flagType[i] = v
	-- end
	self.flagType = G_clone(self.tmpFlagType)
	-- 改到打开界面时处理而不是点击保存按钮时处理
	-- if(self.flagType[2]==0)then
	-- 	self.flagType[2] = 1
	-- end
	-- if(self.flagType[4]==0)then
	-- 	self.flagType[4] = 1
	-- end

	if(self.uiFlagAtAllianceInfo~=nil)then
		self.uiFlagAtAllianceInfo:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(allianceFlagCfg.list[1][self.flagType[1]].pic))
		self.uiFlagAtAllianceInfo:setColor(ccc3(allianceFlagCfg.list[2][self.flagType[2]].col[1],allianceFlagCfg.list[2][self.flagType[2]].col[2],allianceFlagCfg.list[2][self.flagType[2]].col[3]))
	end

	if(self.uiIconAtAllianceInfo~=nil)then
		self.uiIconAtAllianceInfo:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(allianceFlagCfg.list[3][self.flagType[3]].pic))
		self.uiIconAtAllianceInfo:setColor(ccc3(allianceFlagCfg.list[4][self.flagType[4]].col[1],allianceFlagCfg.list[4][self.flagType[4]].col[2],allianceFlagCfg.list[4][self.flagType[4]].col[3]))
		self.uiIconAtAllianceInfo:setVisible(true)
		self:addParticle(self.flagType[3],self.uiIconAtAllianceInfo)
	end
end

function allianceFlagVoApi:allianceChangeFlagCallback(sData)
	allianceFlagVo:initWithData(sData)
	if(allianceFlagVo.data~=nil and SizeOfTable(allianceFlagVo.data)>0)then
		self.flagType = G_clone(allianceFlagVo.data)
		self.tmpFlagType = G_clone(allianceFlagVo.data)
	end

	if(self.uiFlagAtAllianceInfo~=nil)then
		self.uiFlagAtAllianceInfo:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(allianceFlagCfg.list[1][self.flagType[1]].pic))
		self.uiFlagAtAllianceInfo:setColor(ccc3(allianceFlagCfg.list[2][self.flagType[2]].col[1],allianceFlagCfg.list[2][self.flagType[2]].col[2],allianceFlagCfg.list[2][self.flagType[2]].col[3]))
	end

	if(self.uiIconAtAllianceInfo~=nil)then
		self.uiIconAtAllianceInfo:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(allianceFlagCfg.list[3][self.flagType[3]].pic))
		self.uiIconAtAllianceInfo:setColor(ccc3(allianceFlagCfg.list[4][self.flagType[4]].col[1],allianceFlagCfg.list[4][self.flagType[4]].col[2],allianceFlagCfg.list[4][self.flagType[4]].col[3]))
		self.uiIconAtAllianceInfo:setVisible(true)
		self:addParticle(self.flagType[3],self.uiIconAtAllianceInfo)
	end
end

function allianceFlagVoApi:closeFlagUI()
	-- for i,v in ipairs(self.flagType) do
	-- 	self.tmpFlagType[i] = v
	-- end
	self.tmpFlagType = G_clone(self.flagType)
end

function allianceFlagVoApi:getCurFlagType()
	local t = {}
	-- for i,v in ipairs(self.flagType) do
	-- 	t[i] = v
	-- end
	t = G_clone(self.flagType)
	if(t[2]==0)then
        t[2]=1
    end
    if(t[4]==0)then
        t[4]=1
    end
    --打开旗帜界面则初始化临时变量
    if(self.tmpFlagType[2]==0)then
    	self.tmpFlagType[2]=1
    end
    if(self.tmpFlagType[4]==0)then
    	self.tmpFlagType[4]=1
    end
	return t
end

-- isCreateUI:如果为1，则显示灰色的旗帜  图标不显示
-- showParticle:是否显示粒子效果
function allianceFlagVoApi:getCurFlagAndIcon(iconScale,isCreateUI,showParticle,showPole)
	local allianceFlag = CCSprite:createWithSpriteFrameName(allianceFlagCfg.list[1][self.flagType[1]].pic)
	if(self.flagType[2]==0 and isCreateUI==1)then
		allianceFlag:setColor(ccc3(160,160,160))
	elseif(self.flagType[2]==0)then
		allianceFlag:setColor(ccc3(allianceFlagCfg.list[2][1].col[1],allianceFlagCfg.list[2][1].col[2],allianceFlagCfg.list[2][1].col[3]))
	else
		allianceFlag:setColor(ccc3(allianceFlagCfg.list[2][self.flagType[2]].col[1],allianceFlagCfg.list[2][self.flagType[2]].col[2],allianceFlagCfg.list[2][self.flagType[2]].col[3]))
	end
    
    local allianceIcon = CCSprite:createWithSpriteFrameName(allianceFlagCfg.list[3][self.flagType[3]].pic)
    if(self.flagType[2]==0 and isCreateUI==1)then
		allianceIcon:setColor(ccc3(160,160,160))
	elseif(self.flagType[2]==0)then
		allianceIcon:setColor(ccc3(allianceFlagCfg.list[4][1].col[1],allianceFlagCfg.list[4][1].col[2],allianceFlagCfg.list[4][1].col[3]))
	else 
		allianceIcon:setColor(ccc3(allianceFlagCfg.list[4][self.flagType[4]].col[1],allianceFlagCfg.list[4][self.flagType[4]].col[2],allianceFlagCfg.list[4][self.flagType[4]].col[3]))
	end

	if(self.flagType[4]==0 and isCreateUI==1)then
        allianceIcon:setVisible(false)
    end
    allianceIcon:setOpacity(255*0.75)
    if(iconScale==nil)then
    	allianceIcon:setScale(1.2)
    else
    	allianceIcon:setScale(iconScale)
    end
    
    if showParticle==true then
	    self:addParticle(self.flagType[3],allianceIcon)
	end

	if showPole==true then
		local pole = CCSprite:createWithSpriteFrameName("alliancePole.png")
	    pole:setPosition(allianceFlag:getContentSize().width/2,allianceFlag:getContentSize().height+12)
	    pole:setAnchorPoint(ccp(0.5,1))
	    allianceFlag:addChild(pole,-1)
	end

    return allianceFlag,allianceIcon
end

function allianceFlagVoApi:getFlagOnWorldScene(flagIdx,flagColorIdx,iconIdx,iconColorIdx,iconScale)
	local allianceFlag = CCSprite:createWithSpriteFrameName(allianceFlagCfg.list[1][flagIdx].pic)
	if(flagColorIdx==0)then
		allianceFlag:setColor(ccc3(allianceFlagCfg.list[2][1].col[1],allianceFlagCfg.list[2][1].col[2],allianceFlagCfg.list[2][1].col[3]))
	else
		allianceFlag:setColor(ccc3(allianceFlagCfg.list[2][flagColorIdx].col[1],allianceFlagCfg.list[2][flagColorIdx].col[2],allianceFlagCfg.list[2][flagColorIdx].col[3]))
	end
    
    local allianceIcon = CCSprite:createWithSpriteFrameName(allianceFlagCfg.list[3][iconIdx].pic)
    if(flagColorIdx==0)then
		allianceIcon:setColor(ccc3(allianceFlagCfg.list[4][1].col[1],allianceFlagCfg.list[4][1].col[2],allianceFlagCfg.list[4][1].col[3]))
	else
		allianceIcon:setColor(ccc3(allianceFlagCfg.list[4][iconColorIdx].col[1],allianceFlagCfg.list[4][iconColorIdx].col[2],allianceFlagCfg.list[4][iconColorIdx].col[3]))
	end

	if(iconColorIdx==0)then
        -- allianceIcon:setVisible(false)
    end
    allianceIcon:setOpacity(255*0.75)
    if(iconScale==nil)then
    	allianceIcon:setScale(1.2)
    else
    	allianceIcon:setScale(iconScale)
    end
    
    -- self:addParticle(iconIdx,allianceIcon)

    return allianceFlag,allianceIcon
end

function allianceFlagVoApi:getCurFlagTypeForAllianceCreate()
	local t = G_clone(self.tmpFlagType)
	if(t[2]==0 and t[4]==0)then
		return nil
	else
		return t
	end
end

function allianceFlagVoApi:getCurFlagTypeForAllianceEdit()
	local t = G_clone(self.tmpFlagType)
	if(t[2]==0)then
		t[2]=1
	end
	if(t[4]==0)then
		t[4]=1
	end
	return t
end

-- 设置军团旗帜
function allianceFlagVoApi:setFlagType(flagType)
	self.flagType = G_clone(flagType)
end

-- 设置临时军团旗帜
function allianceFlagVoApi:setTmpFlagType(flagType)
	self.tmpFlagType = G_clone(flagType)
end

-- 创建军团时随机生成旗帜
function allianceFlagVoApi:randFlagTypeForCreate()
	if self.flagType[2]~=0 and self.flagType[4]~=0 then
		do return end
	end
	local randNum = 0
	for k,v in pairs(allianceFlagCfg.list) do
		randNum = math.random(1,SizeOfTable(v))
		self.flagType[k] = randNum
		self.tmpFlagType[k] = randNum
	end
end

function allianceFlagVoApi:showSelectAllianceFlagDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/allianceDialogNew/allianceFlagDialog"
	local td = allianceFlagDialog:new()
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("alliance_flag_create_title"),true,layerNum)
	sceneGame:addChild(dialog,layerNum)
end

-- 是否首次设置军团旗帜
function allianceFlagVoApi:isFirstSetFlag()
	return self.firstSetFlag
end

function allianceFlagVoApi:reset()
	self.flagType = {1,0,1,0}
	self.tmpFlagType = {1,0,1,0}

	self.uiFlag = nil
	self.uiIcon = nil
	self.uiFlagTypeSlider = nil
	self.uiIconTypeSlider = nil
	self.uiDiamond = nil
	self.uiFlagAtAllianceInfo = nil
	self.uiIconAtAllianceInfo = nil
	self.uiTextTip=nil
	self.isTextTipHide=false
	self.firstSetFlag = false
end

function allianceFlagVoApi:clear()
	allianceFlagVo:resetData()
	self:reset()
end 