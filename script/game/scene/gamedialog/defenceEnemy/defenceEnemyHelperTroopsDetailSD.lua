-- 抵抗叛军（团员协助部队详情弹板）
defenceEnemyHelperTroopsDetailSD=smallDialog:new()

function defenceEnemyHelperTroopsDetailSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.allTabs = nil
    self.selectedTabIndex = 1
    self.layerTb = nil

    return nc
end

function defenceEnemyHelperTroopsDetailSD:init(bgSrc, size, layerNum, titleStr, dataTb, closeCallBack)
    -- {troopsData = helpTroopsData, nameStr = allianceName, headId = headId, apic = apic, bpic = bpic, huid = huid} 
    -- huid 协防这个人的人的uid
    self.dataTb = dataTb
    self.layerNum = layerNum
    self.troopsData = dataTb.troopsData
    self.botHeight = 0
    self.closeCallBack = closeCallBack
    local isSelfTroops = (dataTb.huid == playerVoApi:getUid())
    if isSelfTroops == true then
        self.botHeight = 80
    end

    local function nilFunc()

    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,CCRect(134,100,2,1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)

    local function close()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end 
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    -- 标题
    local tfs = G_getLS(24,20)
    local titleLb=GetTTFLabelWrap(titleStr,tfs,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    local posX = titleLb:getContentSize().width/2 - (self.bgSize.width/2 - closeBtnItem:getContentSize().width)
    if posX < 0 then
        posX = 0
    end
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2 - posX,self.bgSize.height-23))
    dialogBg:addChild(titleLb,1)
    titleLb:setColor(G_ColorYellowPro)


    -- 背景
    local botBg = G_addScale9Sp(dialogBg, ccp(self.bgSize.width/2, self.botHeight), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(self.bgSize.width - 4, self.bgSize.height - 50 - self.botHeight), {anchorCcp=ccp(0.5, 0), childNum=1})
    botBg:setOpacity(120)
    -- tab按钮
    local topHeight = self:initTopContent()
    self.allTabs={}
    local tabBtn=CCMenu:create()
    -- 舰队 将领 超级装备 AI部队
    local tabStrTb = {getlocal("fleetInfoTitle2"),getlocal("heroTitle"),getlocal("superEquip_title"),getlocal("aitroops_title")}
    -- local tabStrTb = {getlocal("fleetInfoTitle2"),getlocal("heroTitle"),getlocal("aitroops_title")}
    self.allTabNum = SizeOfTable(tabStrTb)

    local btnW1=(self.bgSize.width - 20)/#tabStrTb - 10
    local midW1=10
    local sx=G_getCenterSx(self.bgSize.width, btnW1, #tabStrTb, midW1)
    local tabPosY = self.bgSize.height - 50 - topHeight
    for k,v in pairs(tabStrTb) do
        local function tabClick()
            return self:tabClick(k)
        end
        local picName,picNameDown = self:getTabPic()
        local tabBtnItem = CCMenuItemImage:create(picName,picNameDown,picNameDown)
        tabBtnItem:setAnchorPoint(CCPointMake(0.5, 1))
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(ccp(sx + (k-1)*(btnW1 + midW1), tabPosY))
        tabBtn:addChild(tabBtnItem)
        self.allTabs[k]=tabBtnItem

        local lb=GetTTFLabelWrap(v,G_getLS(20,12),CCSizeMake(btnW1,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(getCenterPoint(tabBtnItem))
        lb:setTag(31)
        tabBtnItem:addChild(lb)
    end
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    tabBtn:setPosition(ccp(0,0))
    dialogBg:addChild(tabBtn, 2)

    -- 撤回协防按钮
    if isSelfTroops == true then
        local function callBackTroops()
            -- 活动结束
            if defenceEnemyVoApi:getDefenceEndFlag() == 1 then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acOver"), 28)
                do return end
            end
    
            local function sureFunc()
                local function callback()
                    if self.closeCallBack then
                        self.closeCallBack()
                    end
                    self:close()
                end
                defenceEnemyVoApi:callBackSelfTroops(callback)
            end
            -- 二次提示
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFunc,getlocal("dialog_title_prompt"),getlocal("rebelReactor_lb83"),nil,self.layerNum+1)
        end
        local backBtn = G_addBtn(dialogBg, self.layerNum, ccp(G_SW/2, self.botHeight/2), getlocal("ac_smpm_lb30"), "ac_common_btn17.png", "ac_common_btn18.png", callBackTroops, {touchNum=3, anchorCcp=ccp(0.5, 0.5), childNum=1})    
    end


    self:initTabContent(tabPosY - G_getH(self.allTabs[1]) - 2 - self.botHeight)

    self:tabClick(1)
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setPosition(ccp(0,0))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    return self.dialogLayer
    
end

-- 头部信息（团员头像 名字 描述文字）
function defenceEnemyHelperTroopsDetailSD:initTopContent()
    local topHeight = 150
    local fontSize = G_getLS(20,18)

	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp = CCSprite:create("public/platWar/platWar_troopIndex.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5, 1))
    jpgBgSp:setPosition(self.bgSize.width/2, self.bgSize.height - 50)
    jpgBgSp:setScaleX((self.bgSize.width-10)/G_getW(jpgBgSp))
    jpgBgSp:setScaleY(topHeight/G_getH(jpgBgSp))
    self.bgLayer:addChild(jpgBgSp, 1)

    -- 团员头像
    local headId = self.dataTb.headId or playerVoApi:getDefaultPic(1) -- 头像相关
    local apic = self.dataTb.apic or ""
    local bpic = self.dataTb.bpic or ""

    local headBgWidth = 120
    local headBg = G_addScale9Sp(self.bgLayer, ccp(10, self.bgSize.height - 50 - topHeight/2), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(headBgWidth, headBgWidth), {anchorCcp=ccp(0, 0.5), childNum = 2})
    headBg:setOpacity(0)
    local playerIcon = playerVoApi:getPlayerPhotoSpGroup(headId,{apic,bpic},"Icon_BG.png",nil)
            
    if playerIcon then
        playerIcon:setAnchorPoint(ccp(0.5, 0.5))
        playerIcon:setPosition(getCenterPoint(headBg))
        headBg:addChild(playerIcon,2)
        playerIcon:setScale(headBgWidth/playerIcon:getContentSize().height)
    end

    -- 名字
    local nameStr = self.dataTb.nameStr or ""
    local nameLb = G_addWrapLb(self.bgLayer, ccp(headBg:getPositionX() + G_getW(headBg) + 20, headBg:getPositionY() + G_getH(headBg)/2 - 30), nameStr, fontSize, self.bgSize.width - (headBg:getPositionX() + G_getW(headBg) + 10) - 10, {fColor=G_ColorWhite, anchorCcp=ccp(0, 1), childNum=2})

    return topHeight
end

-- 部队的详细信息
function defenceEnemyHelperTroopsDetailSD:initTabContent(beginY)
	local fontSize = G_getLS(20,18)
    if self.layerTb==nil then
		self.layerTb = {}
        local layerWidth = self.bgSize.width
        local tvWidth = layerWidth - 4

	    for kk=1,self.allTabNum do
            local tvHeight = beginY
            local blackBgPosY = 5

	        local layer = CCLayer:create()
	        layer:setContentSize(CCSizeMake(layerWidth, tvHeight))
	        layer:setAnchorPoint(ccp(0, 0))
            layer:setPosition(-9999, self.botHeight)
	        layer:setVisible(false)

            -- tv下面的黑背景
            local function nilFunc()
            end
            local blackBgHeight = tvHeight - blackBgPosY
            local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
            blackBg:setContentSize(CCSize(tvWidth, blackBgHeight))
            blackBg:setAnchorPoint(ccp(0.5,0))
            blackBg:setPosition(self.bgSize.width/2, blackBgPosY)
            blackBg:setOpacity(0)
            layer:addChild(blackBg, 1)

	        self.bgLayer:addChild(layer, 2)
			self.layerTb[kk] = layer

	        if kk==self.selectedTabIndex then
	            layer:setPositionX(0)
	            layer:setVisible(true)
			end

            if kk == 1 then -- 部队
                self:initFleet(blackBg)
            elseif kk == 2 then -- 将领
                self:initHero(blackBg)
            elseif kk == 3 then -- 超级装备
                self:initSuperEquip(blackBg)
            elseif kk == 4 then -- AI部队
                self:initAI(blackBg)
			end
	    end
	end
end

-- 舰队信息
function defenceEnemyHelperTroopsDetailSD:initFleet(parent)

    local fontSize = G_getLS(20,18)
    local oneRowNum = 2
    local lineNum = math.ceil(6/oneRowNum)
    local parentWidth = G_getW(parent)
    local parentHeight = G_getH(parent)
    local fleetScale = 0.5
    local sx = 10
    local interval = 10
    local bgWidth = (parentWidth - (sx*2) - interval*(oneRowNum-1))/oneRowNum
    local bgHeight = (parentHeight - (sx*2) - interval*(lineNum-1))/lineNum
    local troopsData = self.troopsData.troops or {}
    for i = 1, 6 do
        local posX = (math.ceil(i/3) == 1) and (sx + (oneRowNum - 1) * (bgWidth + interval)) or sx
        local posY = (i%3 == 0) and (parentHeight - sx - 2 * (bgHeight + interval)) or (parentHeight - sx - ((i%3) - 1) * (bgHeight + interval))
        
        -- 船下面的底板
        local fleetBkg = G_addScale9Sp(parent, ccp(posX, posY), "acDE_cellBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(bgWidth, bgHeight), {anchorCcp=ccp(0, 1)})
        
        if troopsData[i] and troopsData[i][1] and troopsData[i][2] then
            local fleetId = tonumber(RemoveFirstChar(troopsData[i][1]))
            if tankCfg[fleetId] then

                -- 船的图标
                local fleetSp = tankVoApi:getFleetPicSp(fleetId,function()end,4,true)
                fleetSp:setAnchorPoint(ccp(0, 0.5))
                fleetSp:setPosition(ccp(10, bgHeight/2))
                fleetSp:setScale(fleetScale)
                fleetBkg:addChild(fleetSp,3)
        
                -- 船的名字
                local nameStr = getlocal(tankCfg[fleetId].name)
                local nameLb = G_addWrapLb(fleetBkg, ccp(fleetSp:getPositionX() + G_getW(fleetSp)*fleetScale + 15, fleetSp:getPositionY() + G_getH(fleetSp)/2 * fleetScale), nameStr, fontSize, 160, {anchorCcp=ccp(0, 1), childNum=1, lbType="left"})

                local colcfg=colorCfg[nameStr]
                if colcfg~=nil then
                    nameLb:setColor(colcfg)
                end
                -- 船的数量
                G_addLb(fleetBkg, ccp(nameLb:getPositionX(), fleetSp:getPositionY() - G_getH(fleetSp)/2 * fleetScale), troopsData[i][2], fontSize, {anchorCcp=ccp(0, 0), childNum=1})

            end
        end
        
    end
end

-- 将领信息
function defenceEnemyHelperTroopsDetailSD:initHero(parent)
    local fontSize = G_getLS(20,18)
    local oneRowNum = 2
    local lineNum = math.ceil(6/oneRowNum)
    local parentWidth = G_getW(parent)
    local parentHeight = G_getH(parent)
    local heroIconScale = 0.5
    local sx = 10
    local interval = 10
    local bgWidth = (parentWidth - (sx*2) - interval*(oneRowNum-1))/oneRowNum
    local bgHeight = (parentHeight - (sx*2) - interval*(lineNum-1))/lineNum
    local herosData = self.troopsData.hero or {} -- 将领数据

    for i = 1, 6 do
        local posX = (math.ceil(i/3) == 1) and (sx + (oneRowNum - 1) * (bgWidth + interval)) or sx
        local posY = (i%3 == 0) and (parentHeight - sx - 2 * (bgHeight + interval)) or (parentHeight - sx - ((i%3) - 1) * (bgHeight + interval))
        
        -- 将领头像下面的底板
        local heroBkg = G_addScale9Sp(parent, ccp(posX, posY), "acDE_cellBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(bgWidth, bgHeight), {anchorCcp=ccp(0, 1)})
    
        -- 将领ID
        local heroId = herosData[i]
        local heroCfg = heroVoApi:getHeroListCfg(heroId)
        if heroId and heroCfg then
            local heroData = self.troopsData.hinfo[heroId]
            local starNum=heroData[2] -- 星级
            local level=heroData[1] -- 等级

            -- 将领头像
            local heroSp=heroVoApi:getHeroIcon(heroId, starNum)
            heroSp:setScale(heroIconScale)
            heroSp:setAnchorPoint(ccp(0, 0.5))
            heroSp:setPosition(ccp(30, bgHeight/2))
            heroBkg:addChild(heroSp)
    
            -- 将领名字
            local nameStr = getlocal(heroCfg.heroName)
            local nameLb = G_addLb(heroBkg, ccp(heroSp:getPositionX() + G_getW(heroSp)*heroIconScale + 15, heroSp:getPositionY() + G_getH(heroSp)/2 * heroIconScale), nameStr, fontSize, {anchorCcp=ccp(0, 1), childNum=1})

            -- 将领等级
            G_addLb(heroBkg, ccp(nameLb:getPositionX(), heroSp:getPositionY() - G_getH(heroSp)/2 * heroIconScale), G_LV()..level, fontSize, {anchorCcp=ccp(0, 0), childNum=1})

        end
    end
end

 -- 超级装备
function defenceEnemyHelperTroopsDetailSD:initSuperEquip(parent)
    local beginY = G_getH(parent) - 20
    local superEquipData = self.troopsData.equip
    local treeSkill = nil -- 超级装备技能
	if self.troopsData and self.troopsData.equipSkill then
		treeSkill = self.troopsData.equipSkill
	end
    if superEquipData then
        local equipCfg,equipSkill,equipStrong,equipVo
		local equipArr
		if superEquipData and superEquipData ~= 0 and superEquipData ~= "" then
			equipArr = Split(superEquipData,"-")
			if equipArr and SizeOfTable(equipArr) > 1 then
                equipCfg = superEquipVoApi:getEquipCfgById(equipArr[1])
                local attUp,strong,posTb = superEquipVoApi:getAttAndStrongAndSkillForReport(equipArr)
                equipSkill = superEquipVoApi:getSEMasterSkillsByPosTb(posTb,equipArr)
			    equipStrong = strong
			else
		        equipCfg,equipVo = superEquipVoApi:getEquipCfgById(superEquipData)
		        if equipCfg then
		        	if equipCfg.skill then
				        equipSkill = equipCfg.skill
				    end
				    if equipCfg.redKey then
						superEquipData = equipCfg.redKey
					end
			        equipStrong=equipCfg.qiangdu
			    end
			end
		end

        local equipIcon
	    if superEquipData and superEquipData ~= 0 and superEquipData ~= "" then
	    	if equipArr and SizeOfTable(equipArr) > 1 then
                local _,__,posTb = superEquipVoApi:getAttAndStrongAndSkillForReport(equipArr)
	    		local colorTb = superEquipVoApi:getMasterPosEquipColorTbByPosTb(posTb)
                equipIcon = superEquipVoApi:getMasterIconWithBg(equipArr[1],equipStrong,equipArr[5],colorTb)
	    	else
		        equipIcon = superEquipVoApi:getEquipIcon(superEquipData,nil,nil,nil,equipStrong,nil,nil,nil,myEquipVo)
		    end
	    else
	    	equipIcon = superEquipVoApi:getEquipIconNull()
	    end
	    equipIcon:setAnchorPoint(ccp(0.5,1))
	    equipIcon:setPosition(ccp(parent:getContentSize().width/2, beginY))
	    parent:addChild(equipIcon)

        local gsize = G_getLS(20, 16)
	    --装备信息（技能+强度）
	    if equipSkill ~= nil then
	    	if equipArr and SizeOfTable(equipArr) > 1 then
	    		local startY = beginY - equipIcon:getContentSize().height - 25
		    	for i=1,SizeOfTable(equipSkill) do
		    		local skillLb=GetTTFLabelWrap(superEquipVoApi:getEquipSkillNameById(equipSkill[i][1],equipSkill[i][2]),gsize,CCSizeMake(parent:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
					skillLb:setAnchorPoint(ccp(0.5,0.5))
					skillLb:setPosition(ccp(parent:getContentSize().width/2,startY))
					parent:addChild(skillLb)
					startY = startY - G_getH(skillLb)/2 - 15
		    	end
		    else
				local skillLb=GetTTFLabelWrap(superEquipVoApi:getEquipSkillNameById(equipSkill[1],equipSkill[2]),gsize,CCSizeMake(parent:getContentSize().width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
				skillLb:setAnchorPoint(ccp(0.5,0.5))
				skillLb:setPosition(ccp(parent:getContentSize().width/2, beginY - equipIcon:getContentSize().height - 25))
				parent:addChild(skillLb)
			end
		end

        -- 添加装备技能图标
	    if redEquipVoApi:techTreeOpen()==true then
	    	local function showEquipSkillIcon(skillStr,parent)
	    		local classId,skillId = redEquipVoApi:getClassAndSkillId(skillStr)
		        local cfg = redEquipVoApi:getTreeSkillCfg(classId,skillId)
		        if cfg then
		            local skillIconSp1 = CCSprite:createWithSpriteFrameName(cfg.icon)
		            skillIconSp1:setAnchorPoint(ccp(0.5,0.5))
		            skillIconSp1:setPosition(163,165)
		            skillIconSp1:setScale(35/skillIconSp1:getContentSize().height)
		            parent:addChild(skillIconSp1,10)

		            local skillIconBg = CCSprite:createWithSpriteFrameName("equipTree_skillBg1.png")
		            skillIconBg:setAnchorPoint(ccp(0.5,0.5))
		            skillIconBg:setPosition(163,165)
		            skillIconBg:setScale(50/skillIconSp1:getContentSize().height)
		            parent:addChild(skillIconBg,9)
		        end
	    	end
	    	showEquipSkillIcon(treeSkill,equipIcon)
	    end
    end
end

-- AI部队
function defenceEnemyHelperTroopsDetailSD:initAI(parent)
    local fontSize = G_getLS(20,18)
    local oneRowNum = 2
    local lineNum = math.ceil(6/oneRowNum)
    local parentWidth = G_getW(parent)
    local parentHeight = G_getH(parent)
    local heroIconScale = 0.5
    local sx = 10
    local interval = 10
    local bgWidth = (parentWidth - (sx*2) - interval*(oneRowNum-1))/oneRowNum
    local bgHeight = (parentHeight - (sx*2) - interval*(lineNum-1))/lineNum
    local aiData = self.troopsData.aitroops or {} -- AI数据

    for i = 1, 6 do
        local posX = (math.ceil(i/3) == 1) and (sx + (oneRowNum - 1) * (bgWidth + interval)) or sx
        local posY = (i%3 == 0) and (parentHeight - sx - 2 * (bgHeight + interval)) or (parentHeight - sx - ((i%3) - 1) * (bgHeight + interval))
        
        -- 底板
        local heroBkg = G_addScale9Sp(parent, ccp(posX, posY), "acDE_cellBkg.png", CCRect(15, 15, 1, 1), CCSizeMake(bgWidth, bgHeight), {anchorCcp=ccp(0, 1)})
    
        local v=aiData[i]
        if v and v~=0 then
            local avo=nil
            local aidArr=Split(v,"-")
            if #aidArr>1 then
                avo=aiVo:new(aidArr[1], {aidArr[2], aidArr[4], aidArr[3]})
            end
            self:addAiSp(heroBkg, i, avo, avo==nil)
        end
    end

end

function defenceEnemyHelperTroopsDetailSD:addAiSp(parent, pos, aiVo, isDel)
    if aiVo==nil then -- 没AI的
        local spDelect=CCSprite:createWithSpriteFrameName("ai_lock.png")
        spDelect:setAnchorPoint(ccp(0.5,0.5))
        spDelect:setPosition(G_getW(parent)*0.5, G_getH(parent)*0.5-20)
        parent:addChild(spDelect,5)
        return
    end

    local pW=G_getW(parent)
    local pH=G_getH(parent)
    local midY=pH*0.5
    local quality=aiVo.aiCfg.quality

    -- 品质底图
    G_addSp(parent, ccp(20,midY), G_iconBgTb[quality], {scale=0.76, anchorCcp=ccp(0,0.5)})
    -- 图标
    local siSp=G_addSp(parent, ccp(20,midY), aiVo.icon , {scale=0.76, anchorCcp=ccp(0,0.5)})
    -- 名字
    G_addWrapLb(parent, ccp(110, midY), aiVo.name, G_getLS(20,16), 150, {fColor=G_ColorAiTb[quality], anchorCcp=ccp(0,0), childNum=0})
    -- 等级
    G_addLb(parent, ccp(110, midY), G_LV()..aiVo.lv, 20, {anchorCcp=ccp(0,1), childNum=2})
    -- 强化等级
    G_addSp(parent, ccp(45,midY+20), "ai_redBkg.png" , {scale=0.8, anchorCcp=ccp(0.5,0.5), childNum=2})
    G_addLb(parent, ccp(45,midY+20), aiVo.qhLv, 18, {scale=0.8, anchorCcp=ccp(0.5,0.5), childNum=3})
end

function defenceEnemyHelperTroopsDetailSD:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if k==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:switchTab(idx)
end

function defenceEnemyHelperTroopsDetailSD:switchTab(tabIdx)
    if tabIdx==nil then
        tabIdx=1
    end
    for i=1,self.allTabNum do
        if(i==tabIdx)then
            if(self.layerTb[i]~=nil)then
                self.layerTb[i]:setPosition(ccp(0, self.botHeight))
                self.layerTb[i]:setVisible(true)
            end
        else
            if(self.layerTb[i]~=nil)then
                self.layerTb[i]:setPosition(ccp(999999, self.botHeight))
                self.layerTb[i]:setVisible(false)
            end
        end
    end
end

function defenceEnemyHelperTroopsDetailSD:getTabPic()
    local picName,picNameDown
    if self.allTabNum>=4 then
        picName,picNameDown = G_getTabPicName(3)
    elseif self.allTabNum>=2 then
        picName,picNameDown = G_getTabPicName(1)
    else
        picName,picNameDown = G_getTabPicName(2)
    end
    return picName,picNameDown
end

function defenceEnemyHelperTroopsDetailSD:dispose()
    spriteController:removeTexture("public/platWar/platWar_troopIndex.jpg")
    self.layerNum = nil
    self.allTabNum = nil
    self.botHeight = nil
    for k1, v1 in pairs(self.layerTb) do
        if self.layerTb[k1] then
            self.layerTb[k1] = nil
        end
    end
    self.layerTb = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
	if self.dialogLayer~=nil then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer = nil
    end
    self = nil
end