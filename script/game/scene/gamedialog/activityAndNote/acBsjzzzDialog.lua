-- 宝石精准转置
acBsjzzzDialog=commonDialog:new()

function acBsjzzzDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.selectStone = nil
    self.chooseFlag = false
    self.selectAtt = nil -- 选择的属性类型
    self.selectAttQuality = nil -- 选择的属性品质

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/dimensionalWar/dimensionalWar.plist")
    return nc
end 

function acBsjzzzDialog:initTableView()
    local function realSwitchSubTab()

        if alienWeaponStoneVoApi:checkFuncOpen()==true then
            local function realInitSuccess()
                self:initContent()
            end
            alienWeaponStoneVoApi:requestInit(realInitSuccess) -- 初始化宝石数据
        else
            self:initContent()
        end
    end
    acBsjzzzVoApi:requestInitData(realSwitchSubTab)
end

function acBsjzzzDialog:initContent()
    if self.bgLayer == nil then
        do return end
    end
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    local vo=acBsjzzzVoApi:getAcVo()
    local fontSize = G_getLS(20, 18)
    local sy=G_VisibleSizeHeight-80

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	local bkg = G_addSp_noPlist(self.bgLayer, "public/acBsjzzz/acBsjzzzBkg.jpg", ccp(G_VisibleSizeWidth*0.5,sy + 5), {anchorCcp=ccp(0.5,1), childNum=1, touchNum=4, layerNum=self.layerNum})
	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    

    -- 活动时间
	local timebg=G_addScale9Sp(bkg, ccp(G_getW(bkg)/2, G_getH(bkg) - 5), "acHhjj_kuang3.png", CCRect(15,23,1,1), CCSizeMake(G_getW(bkg) - 10 , 60), {anchorCcp=ccp(0.5,1)})
    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, timebg:getContentSize().height - 5), getlocal("activity_timeLabel"), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})
    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, 5), acBsjzzzVoApi:getTimeStr(), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})

    self:runEff(bkg, ccp(G_SW/2 + 5, G_getH(bkg) - G_getH(timebg) - 155)) -- 闪光的一个效果

    -- i
    G_addInfoBtn(timebg, self.layerNum, ccp(G_getW(timebg) - 25, G_getH(timebg)/2), 3, "ac_bsjzzz_info", {childNum=5, anchorCcp=ccp(1, 0.5), paramTb={}})

    -- 活动描述
    self.changeLb = G_addWrapLb(bkg, ccp(G_getW(bkg)/2, timebg:getPositionY() - G_getH(timebg) - 35), getlocal("ac_bsjzzz_desc"), fontSize, G_getW(bkg) - 10, {anchorCcp=ccp(0.5, 1), lbType="center"})
    self.changeLb:setVisible(false)

    local tvHeight = sy - 120 - 5
    local len=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,tvHeight)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0, 0), nil, CCSizeMake(G_SW, tvHeight), callFun, callFun2, tvHeight, len, {childNum=3})
    -- 转置记录
    local function showRecord()
        local function requestCallBack(logList)
            local sd = acBsjzzzLogDialog:new()
            sd:init(self.layerNum+1,CCSizeMake(530, 740),logList)
        end
        acBsjzzzVoApi:log(requestCallBack)
    end
    local recordSp = G_addSp(self.bgLayer, ccp(G_SW - 20, sy - 370), "ac_bsjzzz_record.png", {layerNum=self.layerNum, touchNum=5, callFun=showRecord, anchorCcp=ccp(1, 0), childNum=4})
end

function acBsjzzzDialog:runEff(parent, pos)
    local bot_light_eff -- 底部光
    local frame_light_eff -- 边框光
    local shi_light_eff -- 实体光
    local xu_light_eff -- 虚的光

    local function nilFun()
    end

    bot_light_eff=LuaCCSprite:createWithSpriteFrameName("light_di_000.png",nilFun)
    bot_light_eff:setScale(2)
    bot_light_eff:setAnchorPoint(ccp(0.5, 0.5))
    bot_light_eff:setPosition(ccp(pos.x, pos.y - 30))
    parent:addChild(bot_light_eff, 2)

    frame_light_eff=LuaCCSprite:createWithSpriteFrameName("light_bian_000.png",nilFun)
    frame_light_eff:setScale(2)
    frame_light_eff:setAnchorPoint(ccp(0.5, 0.5))
    frame_light_eff:setPosition(ccp(pos.x, pos.y))
    parent:addChild(frame_light_eff, 2)

    shi_light_eff=LuaCCSprite:createWithSpriteFrameName("light_shi_000.png",nilFun)
    shi_light_eff:setAnchorPoint(ccp(0.5, 0.5))
    shi_light_eff:setPosition(ccp(pos.x, pos.y))
    parent:addChild(shi_light_eff, 2)

    xu_light_eff=LuaCCSprite:createWithSpriteFrameName("light_xu_000.png",nilFun)
    xu_light_eff:setAnchorPoint(ccp(0.5, 0.5))
    xu_light_eff:setPosition(ccp(pos.x, pos.y))
    xu_light_eff:setScale(1.5)
    parent:addChild(xu_light_eff, 2)
    

    local fadeOut=CCFadeOut:create(1)
    local fadeIn=CCFadeIn:create(1)
    local acArr = CCArray:create()
    acArr:addObject(fadeOut)
    acArr:addObject(fadeIn)
    local seq1 = CCSequence:create(acArr)
    bot_light_eff:runAction(CCRepeatForever:create(seq1))

    local fadeOut1=CCFadeOut:create(1)
    local fadeIn1=CCFadeIn:create(1)
    local acArr1 = CCArray:create()
    acArr1:addObject(fadeOut1)
    acArr1:addObject(fadeIn1)
    local seq2 = CCSequence:create(acArr1)
    frame_light_eff:runAction(CCRepeatForever:create(seq2))

    local fade2 = CCFadeTo:create(1.99, 0)
    local scale = CCScaleTo:create(1.99,2)
    local fade3 = CCFadeTo:create(0.01,255)
    local scale1 = CCScaleTo:create(0.01,1)
    local spawn1 = G_getActionSpawn({fade2,scale})
    local spawn2 = G_getActionSpawn({fade3,scale1})
    local seq3 = G_getActionSequence({spawn1,spawn2})
    local repeat1 = CCRepeatForever:create(seq3)
    shi_light_eff:runAction(repeat1)

    local scale2 = CCScaleTo:create(1.99, 2)
    local scale3=CCScaleTo:create(0.01, 1)
    local function resetScale1()
        xu_light_eff:setScale(1.5)
    end
    local callFunc1=CCCallFuncN:create(resetScale1);

    local acArr4 = CCArray:create()
    acArr4:addObject(scale2)
    acArr4:addObject(scale3)
    acArr4:addObject(callFunc1)
    local seq4 = CCSequence:create(acArr4)
    xu_light_eff:runAction(CCRepeatForever:create(seq4))

    G_setBlendFunc(bot_light_eff, GL_SRC_ALPHA, GL_ONE)
    G_setBlendFunc(frame_light_eff, GL_SRC_ALPHA, GL_ONE)
    G_setBlendFunc(shi_light_eff, GL_SRC_ALPHA, GL_ONE)
    G_setBlendFunc(xu_light_eff, GL_SRC_ALPHA, GL_ONE)

end

function acBsjzzzDialog:tvHandler(cell,idx,cellH)
    local vo = acBsjzzzVoApi:getAcVo()
    local fontSize = G_getLS(22, 18)
    local centerX = G_SW/2
    local lastAttValue, lastColorIdx
    if vo.j ~= 0 and self.chooseFlag == false then
        self.selectStone = alienWeaponStoneVoApi:getStoneVoById(vo.j) -- 上次没保存属性的宝石
    end
    self.changeLb:setVisible(self.changeLb and self.selectStone ~= nil)

    if vo.num ~= 0 and vo.s ~= 0 then
        local skillCfg = alienStoneCfg.skill[vo.s]
        lastAttValue,lastColorIdx = alienWeaponStoneVoApi:getStoneSkillByKey(vo.s,vo.num)
    end

    -- 选择宝石
    local function goSelect()
        if alienWeaponStoneVoApi:checkFuncOpen()==true then
            -- 选择物品后的回调
            local function selectCallBack(stoneVo)
                self.selectStone = stoneVo
                self.chooseFlag = true
                self.selectAtt = nil
                self.selectAttQuality = nil
                self:updateUI()
            end
            
            local function realInitSuccess()
                acBsjzzzVoApi:showStoneSelectDialog(self.layerNum + 1, selectCallBack)
            end

            alienWeaponStoneVoApi:requestInit(realInitSuccess) -- 初始化宝石数据
        else -- 异星宝石系统没解锁
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("aw_stone_open_level",{alienStoneCfg.others.unlocklevel}),28)
        end
    end
    local function nilFunc()
    end
    -- 加号
    local stoneAddSp = G_addSp(cell, ccp(centerX + 5, cellH - 90), "ac_bsjzzz_addSp.png", {layerNum=self.layerNum, touchNum=1, callFun=nilFunc, anchorCcp=ccp(0.5, 0.5), childNum=1})
    
    -- 加号的点击区域
    local stoneSelectBtn = G_addScale9Sp(cell, ccp(stoneAddSp:getPositionX(), stoneAddSp:getPositionY()), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(180, 180), {layerNum=self.layerNum, touchNum=4, callFun=goSelect, anchorCcp=ccp(0.5, 0.5), opacity=0,childNum=2})

    local yPosOffset = 0
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    local beginPosY = stoneSelectBtn:getPositionY() - G_getH(stoneSelectBtn)/2 - 80 - yPosOffset

    -- 底
    local chooseBg = G_addScale9Sp(cell, ccp(centerX, beginPosY), "ac_bsjzzz_content.png", CCRect(6,10,1,1), CCSizeMake(G_SW - 10, 394), {layerNum=self.layerNum, touchNum=4, callFun=nilFunc, anchorCcp=ccp(0.5, 1), opacity=255,childNum=2})

    -- 属性选择
    local attChooseArea1 = G_addScale9Sp(cell, ccp(centerX, beginPosY - 6), "ac_bsjzzz_line_narrow.png", CCRect(18,150,1,1), CCSizeMake(G_SW - 22, 158), {anchorCcp=ccp(0.5, 1), childNum=3})
    local titleBg1 = G_addSp(attChooseArea1, ccp(0, G_getH(attChooseArea1)), "ac_bsjzzz_txtLine.png", {anchorCcp=ccp(0, 1)})
    local title1 = G_addLb(titleBg1, ccp(10, G_getH(titleBg1)/2), getlocal("ac_bsjzzz_lb5"), fontSize, {anchorCcp=ccp(0, 0.5)}) -- 标题
    local iconGold1 = G_addSp(titleBg1, ccp(title1:getPositionX() + G_getW(title1), title1:getPositionY()), "IconGold.png", {anchorCcp=ccp(0,0.5)})-- 钻石图标
    local costLb1 = G_addLb(titleBg1, ccp(iconGold1:getPositionX() + G_getW(iconGold1), iconGold1:getPositionY()), 0, fontSize, {anchorCcp=ccp(0, 0.5)})-- 花费数量
    local descLb1 = G_addWrapLb(attChooseArea1, ccp(G_getW(attChooseArea1)/2, (G_getH(attChooseArea1) - G_getH(titleBg1))/2), getlocal("ac_bsjzzz_lb2"), fontSize, G_getW(attChooseArea1) - 40, {anchorCcp=ccp(0.5, 0.5), lbType="center"}) -- 一行描述

    -- 属性品质选择
    local attChooseArea2 = G_addScale9Sp(cell, ccp(centerX, attChooseArea1:getPositionY() - G_getH(attChooseArea1) - 5), "ac_bsjzzz_line_wide.png", CCRect(27,100,1,1), CCSizeMake(G_getW(attChooseArea1), 107), {anchorCcp=ccp(0.5, 1), childNum=3})
    local titleBg2 = G_addSp(attChooseArea2, ccp(0, G_getH(attChooseArea2)), "ac_bsjzzz_txtLine.png", {anchorCcp=ccp(0, 1)})
    local title2 = G_addLb(titleBg2, ccp(10, G_getH(titleBg2)/2), getlocal("ac_bsjzzz_lb6"), fontSize, {anchorCcp=ccp(0, 0.5)}) -- 标题
    local iconGold2 = G_addSp(titleBg2, ccp(title2:getPositionX() + G_getW(title2), title2:getPositionY()), "IconGold.png", {anchorCcp=ccp(0,0.5)})-- 钻石图标
    local costLb2 = G_addLb(titleBg2, ccp(iconGold2:getPositionX() + G_getW(iconGold2), iconGold2:getPositionY()), 0, fontSize, {anchorCcp=ccp(0, 0.5)})-- 花费数量
    local descLb2 = G_addWrapLb(attChooseArea2, ccp(G_getW(attChooseArea2)/2, (G_getH(attChooseArea2) - G_getH(titleBg2))/2), getlocal("ac_bsjzzz_lb3"), fontSize, G_getW(attChooseArea2) - 40, {anchorCcp=ccp(0.5, 0.5), lbType="center"}) -- 一行描述

    -- 转置结果展示
    local attChooseArea3 = G_addScale9Sp(cell, ccp(centerX, attChooseArea2:getPositionY() - G_getH(attChooseArea2) - 5), "ac_bsjzzz_line_wide.png", CCRect(27,100,1,1), CCSizeMake(G_getW(attChooseArea1), 107), {anchorCcp=ccp(0.5, 1), childNum=3})
    local titleBg3 = G_addSp(attChooseArea3, ccp(0, G_getH(attChooseArea3)), "ac_bsjzzz_txtLine.png", {anchorCcp=ccp(0, 1)})
    local title3 = G_addLb(titleBg3, ccp(10, G_getH(titleBg3)/2), getlocal("ac_bsjzzz_lb7"), fontSize, {anchorCcp=ccp(0, 0.5)}) -- 标题
    local descLb3 = G_addWrapLb(attChooseArea3, ccp(G_getW(attChooseArea3)/2, (G_getH(attChooseArea3) - G_getH(titleBg3))/2), getlocal("ac_bsjzzz_lb4"), fontSize, G_getW(attChooseArea3) - 40, {anchorCcp=ccp(0.5, 0.5), lbType="center"}) -- 一行描述
    local attLbBefore = G_addWrapLb(attChooseArea3, ccp(G_getW(attChooseArea3)/2 - 20, descLb3:getPositionY()), "", fontSize, G_getW(attChooseArea3)/2 - 120, {anchorCcp=ccp(1, 0.5), lbType="right"})
    local attLbAfter = G_addWrapLb(attChooseArea3, ccp(G_getW(attChooseArea3)/2 + 20, descLb3:getPositionY()), "", fontSize, G_getW(attChooseArea3)/2 - 120, {anchorCcp=ccp(0, 0.5), lbType="left"})
    local beforeAttIcon = nil

    local arrowUp = G_addSp(attChooseArea3, ccp(G_getW(attChooseArea3) - 80, descLb3:getPositionY()), "dwArrow1.png" , {anchorCcp=ccp(0, 0.5)})
    local arrowDown = G_addSp(attChooseArea3, ccp(G_getW(attChooseArea3) - 80, descLb3:getPositionY()), "dwArrow2.png" , {anchorCcp=ccp(0, 0.5)})
    arrowUp:setVisible(false)
    arrowDown:setVisible(false)

    -- 钻石数量（总计消耗钻石）
    local iconGold3 = G_addSp(cell, ccp(G_SW/2, 80), "IconGold.png", {anchorCcp=ccp(1,0.5)})-- 钻石图标
    local costLb3 = G_addLb(cell, ccp(iconGold3:getPositionX(), iconGold3:getPositionY()), 0, fontSize, {anchorCcp=ccp(0, 0.5)})-- 花费数量

    local activeCfg

    if self.selectStone ~= nil then
        local stoneVo = self.selectStone
        local checkIconTb = {} -- 属性选择的单选框
        local checkIconTb1 = {} -- 属性品质选择的单选框
        -- local skillStr,colorIdx = alienWeaponStoneVoApi:getStoneSkillById(stoneVo.tid or stoneVo.id) -- 当前属性
        local skillStr,colorIdx = alienWeaponStoneVoApi:getStoneSkillByKey(stoneVo.s, stoneVo.e)
        local skillCfg = alienStoneCfg.skill[stoneVo.s]

        -- 宝石图标背景
        local mIconBg=CCSprite:createWithSpriteFrameName("alien_stone_icon_bg.png")
        mIconBg:setPosition(getCenterPoint(stoneAddSp))
        mIconBg:setAnchorPoint(ccp(0.5, 0.5))
        stoneAddSp:addChild(mIconBg, 1)

        -- 宝石图标
        local mIcon=alienWeaponStoneVoApi:getStoneIcon(goSelect, stoneVo, true)
        mIcon:setPosition(getCenterPoint(mIconBg))
        mIconBg:addChild(mIcon)

        -- 宝石名字
        local nameStr = alienWeaponStoneVoApi:getStoneNameStr(stoneVo.id)
        G_addWrapLb(mIconBg, ccp(G_getW(mIconBg)/2, 0), nameStr, fontSize, 200, {anchorCcp=ccp(0.5, 1), lbType="center"})

        -- 宝石配置
        local stoneCfg = alienWeaponStoneVoApi:getStoneCfgById(stoneVo.id)
        local stoneColor = stoneCfg.color
        activeCfg = acBsjzzzVoApi:getStoneCfgByColor(stoneColor) -- 某个品质宝石的可选属性等的配置

        -- 箭头（中间的绿色的）
        G_addSp(attChooseArea3, ccp(G_getW(attChooseArea3)/2, descLb3:getPositionY()), "ai_arrow2.png" , {anchorCcp=ccp(0.5, 0.5)})

        -- 宝石原本的属性图标
        beforeAttIcon = CCSprite:createWithSpriteFrameName("alien_stone_skill_bg_"..colorIdx..".png")
        beforeAttIcon:setAnchorPoint(ccp(1, 0.5))
        beforeAttIcon:setPosition(80, descLb3:getPositionY())
        attChooseArea3:addChild(beforeAttIcon)

        local skillIcon = CCSprite:createWithSpriteFrameName("alien_stone_skill_"..skillCfg.attr..".png")
        skillIcon:setPosition(getCenterPoint(beforeAttIcon))
        beforeAttIcon:addChild(skillIcon)
        
        local function updateCostLb()
            local cost1 = 0
            if self.selectAtt ~= nil then
                cost1 = activeCfg.price[self.selectAtt]
            end
            costLb1:setString(cost1)
            descLb1:setString(" ")

            local cost2 = 0 -- 总钻石数量
            if self.selectAttQuality ~= nil then
                cost2 = cost1 * activeCfg.qualityPriceRate[self.selectAttQuality]
            end
            costLb2:setString(math.max(cost2 - cost1, 0))
            descLb2:setString(" ")

            -- 属性变化
            descLb3:setString(getlocal(" "))
            attLbBefore:setString(skillStr)
            if colorIdx==0 then
                attLbBefore:setColor(G_ColorWhite)
            else
                attLbBefore:setColor(G_AccessoryColorTb[colorIdx])
            end

            local afterStr = ""
            if self.selectAtt == nil and self.selectAttQuality == nil then -- 两项都没选
                afterStr = "???"
            elseif self.selectAtt ~= nil and self.selectAttQuality == nil then -- 选了属性没选品质
                afterStr = "???".."("..getlocal("ac_bsjzzz_lb8")..")"
            elseif self.selectAttQuality ~= nil then -- 选了品质没选属性
                afterStr = "???".."("..getlocal("ac_bsjzzz_lb9",{getlocal("serverCompetition_ship_color_"..(self.selectAttQuality + 2))})..")"
            end
            if lastAttValue ~= nil and lastColorIdx ~= nil and self.selectStone.tid == vo.j then
                attLbAfter:setString(lastAttValue)
                attLbAfter:setColor(G_AccessoryColorTb[lastColorIdx])
            else
                attLbAfter:setString(afterStr)
                attLbAfter:setColor(G_ColorWhite)
            end

            -- 上升下降箭头的显示
            if lastAttValue ~= nil and vo.num ~= 0 and vo.s ~= 0 and self.selectStone.tid == vo.j and self.selectStone.s == vo.s then
                if self.selectStone.e > vo.num then -- 下降
                    arrowUp:setVisible(false)
                    arrowDown:setVisible(true)
                elseif self.selectStone.e < vo.num then -- 上升
                    arrowUp:setVisible(true)
                    arrowDown:setVisible(false)
                else
                    arrowUp:setVisible(false)
                    arrowDown:setVisible(false)
                end
            else
                arrowUp:setVisible(false)
                arrowDown:setVisible(false)
            end

            -- 总计花费钻石数量
            costLb3:setString(cost2)
            if playerVoApi:getGems()<cost2 then
                costLb3:setColor(G_ColorRed)
            else
                costLb3:setColor(G_ColorWhite)
            end

        end    

        updateCostLb()
        local sx = 20
        local checkWidth = G_getW(attChooseArea1)/3
        local LbW = checkWidth - 110

        for i=1, #activeCfg.attr do

            -- 技能图标
            local skillIcon = CCSprite:createWithSpriteFrameName("alien_stone_skill_"..activeCfg.attr[i]..".png")
            skillIcon:setAnchorPoint(ccp(0, 0.5))
            skillIcon:setPosition(ccp(sx + (i-1)*checkWidth, descLb1:getPositionY()))
            attChooseArea1:addChild(skillIcon)

            --技能名字
            local attNameStr = getlocal("property_"..activeCfg.attr[i]) -- 属性名字
            local checkLabel = GetTTFLabel(attNameStr,fontSize)
            if checkLabel:getContentSize().width > LbW then
                checkLabel = GetTTFLabelWrap(attNameStr,fontSize,CCSize(LbW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            end
            checkLabel:setAnchorPoint(ccp(0,0.5))
            checkLabel:setPosition(ccp(skillIcon:getPositionX() + G_getW(skillIcon) + 5, descLb1:getPositionY()))
            attChooseArea1:addChild(checkLabel)

            -- 选择框
            local function checkClick(hd,fn,idx)
                self.selectAtt = idx
                for j=1, #activeCfg.attr do
                    if j == self.selectAtt then
                        checkIconTb[j]:setVisible(true)
                    else
                        checkIconTb[j]:setVisible(false)
                    end
                end
                updateCostLb()
            end

            

            local checkBg = LuaCCSprite:createWithSpriteFrameName("ac_bsjzzz_unselect.png",nilFunc)
            checkBg:setAnchorPoint(ccp(0, 0.5))
            -- checkBg:setTouchPriority(-(self.layerNum-1)*20-4)
            checkBg:setPosition(ccp(checkLabel:getPositionX() + LbW, descLb1:getPositionY()))
            attChooseArea1:addChild(checkBg)
            -- checkBg:setTag(i)

            local checkTouch = G_addScale9Sp(attChooseArea1, ccp(checkBg:getPositionX() + G_getW(checkBg)/2, descLb1:getPositionY()), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(60, 60), {anchorCcp=ccp(0.5, 0.5), opacity=0, callFun=checkClick, layerNum=self.layerNum, tag=i, touchNum=4})

            local checkIcon = CCSprite:createWithSpriteFrameName("ac_bsjzzz_selected.png")
            checkIcon:setPosition(getCenterPoint(checkBg))
            checkBg:addChild(checkIcon)
            checkIcon:setVisible(false)
            checkIconTb[i]=checkIcon

            if i == self.selectAtt then
                checkIcon:setVisible(true)
            end

        end

        -- 品质选择单选框
        for i=1, #activeCfg.quality do

            -- 品质图标

            -- 品质名Lb
            local attQualityStr = getlocal("ac_bsjzzz_lb15", {getlocal("serverCompetition_ship_color_"..(activeCfg.quality[i] + 2))}) -- 属性品质
            local checkLabel1 = GetTTFLabel(attQualityStr,fontSize)
            if checkLabel1:getContentSize().width > (LbW + 33) then
                checkLabel1 = GetTTFLabelWrap(attQualityStr,fontSize,CCSize(LbW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            end
            checkLabel1:setAnchorPoint(ccp(0,0.5))
            checkLabel1:setPosition(ccp(sx + (i-1)*checkWidth, descLb2:getPositionY()))
            checkLabel1:setColor(G_AccessoryColorTb[activeCfg.quality[i] + 2])
            attChooseArea2:addChild(checkLabel1)

            local function checkClick1(hd,fn,idx)
                self.selectAttQuality = idx
                for j=1, #activeCfg.quality do
                    if j == self.selectAttQuality then
                        checkIconTb1[j]:setVisible(true)
                    else
                        checkIconTb1[j]:setVisible(false)
                    end
                end
                updateCostLb()
            end
            local checkBg1 = LuaCCSprite:createWithSpriteFrameName("ac_bsjzzz_unselect.png",checkClick1)
            checkBg1:setAnchorPoint(ccp(0, 0.5))
            -- checkBg1:setTouchPriority(-(self.layerNum-1)*20-4)
            checkBg1:setPosition(ccp(checkLabel1:getPositionX() + (LbW + 33), descLb2:getPositionY()))
            attChooseArea2:addChild(checkBg1)
            -- checkBg1:setTag(i)

            local checkTouch = G_addScale9Sp(attChooseArea2, ccp(checkBg1:getPositionX() + G_getW(checkBg1)/2, descLb2:getPositionY()), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(60, 60), {anchorCcp=ccp(0.5, 0.5), opacity=0, callFun=checkClick1, layerNum=self.layerNum, tag=i, touchNum=4})

            local checkIcon1 = CCSprite:createWithSpriteFrameName("ac_bsjzzz_selected.png")
            checkIcon1:setPosition(getCenterPoint(checkBg1))
            checkBg1:addChild(checkIcon1)
            checkIcon1:setVisible(false)
            checkIconTb1[i]=checkIcon1

            if i == self.selectAttQuality then
                checkIcon1:setVisible(true)
            end

        end
    end

    local function btnHandler(tag)
        if tag == 1 then -- 转置
            if self.selectStone ~= nil then

                local totalCost = 0 -- 需要花费的钻石数
                local costBase = 0
                if self.selectAtt ~= nil and activeCfg then
                    costBase = activeCfg.price[self.selectAtt]
                end
    
                if self.selectAttQuality ~= nil and activeCfg then
                    totalCost = costBase * activeCfg.qualityPriceRate[self.selectAttQuality]
                end

                if self.selectAtt == nil then -- 没选属性
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bsjzzz_lb11"),30)
                    do return end
                end
                if self.selectAttQuality == nil then -- 没选品质
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bsjzzz_lb12"),30)
                    do return end
                end

                local function requestCallBack()
                    local diffGems = playerVoApi:getGems()-totalCost
                    playerVoApi:setValue("gems",diffGems)
                    -- 转置成功的提示
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bsjzzz_lb18"),30)
                    self:updateUI() -- 刷新
                end
                local function washFun()
                    acBsjzzzVoApi:wash(self.selectStone.tid, self.selectAtt, self.selectAttQuality, requestCallBack) -- 转置
                end

                local function sure()
                    G_checkGem(totalCost,getlocal("ac_bsjzzz_lb17",{totalCost}),self.layerNum + 2, washFun)
                end

                if acBsjzzzVoApi:isSave() == false then -- 没保存
                    -- smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sure,getlocal("dialog_title_prompt"),getlocal("ac_bsjzzz_lb19"),nil,self.layerNum+1,nil,nil,nilFunc,getlocal("confirm"),getlocal("cancel"))
                    acBsjzzzVoApi:showDailyPrompt(self.layerNum + 1, getlocal("ac_bsjzzz_lb19"), "bsjzzzTip", sure)
                    do return end
                end

                sure()
            else -- 没选宝石
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nilFunc,getlocal("dialog_title_prompt"),getlocal("ac_bsjzzz_lb10"),nil,self.layerNum+1,nil,nil,goSelect,getlocal("cancel"),getlocal("activity_heartOfIron_goto"))
                do return end
            end
            
        elseif tag == 2 then -- 保存
            if vo.j ~= 0 then
                local function requestCallBack()
                    -- 保存成功的提示
                    -- self.selectStone = nil
                    alienWeaponStoneVoApi:resetInitFlag()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("save_success"),30)
                    eventDispatcher:dispatchEvent("alienWeapon.stone.wash")
                    self:updateUI() -- 刷新
                end
                -- 保存
                local function saveHandler()
                    -- if beforeAttIcon ~=nil then
                    --     beforeAttIcon:removeFromParentAndCleanup(true)
                    --     beforeAttIcon = nil
                    --     local skillStrSave,colorIdxSave = alienWeaponStoneVoApi:getStoneSkillByKey(vo.s,vo.num) -- 转置后的属性
                    --     if skillStrSave ~= nil and colorIdxSave ~= nil then
                    --         attLbAfter:setString(lastAttValue)
                    --         attLbAfter:setColor(G_AccessoryColorTb[lastColorIdx])
                    --     else
                    -- end
                    self.selectStone.e = vo.num
                    self.selectStone.s = vo.s


                    acBsjzzzVoApi:save(vo.j, requestCallBack)
                end

                -- 判断属性是否降低
                local function secondConfirm()
                    if self.selectStone and lastAttValue ~= nil and vo.num ~= 0 and vo.s ~= 0 and self.selectStone.tid == vo.j and self.selectStone.s == vo.s then
                        if self.selectStone.e > vo.num then -- 下降
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),saveHandler,getlocal("dialog_title_prompt"),getlocal("ac_bsjzzz_lb21"),nil,self.layerNum+1,nil,nil,nilFunc,getlocal("confirm"),getlocal("cancel"))
                        else
                            saveHandler()
                        end
                    else
                        saveHandler()
                    end
                end

                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),secondConfirm,getlocal("dialog_title_prompt"),getlocal("ac_bsjzzz_lb20"),nil,self.layerNum+1,nil,nil,nilFunc,getlocal("collect_border_save"),getlocal("cancel"))
            end
        end

    end

    -- 转置按钮 -- 需要判断属性保没保存
    local btnWash, btnWashMenu = G_addBtn(cell, self.layerNum+1, ccp(G_SW*0.5, 10), getlocal("ac_bsjzzz_lb1"), "ac_common_btn1.png", "ac_common_btn2.png", btnHandler, {anchorCcp=ccp(0.5,0), tag=1})

    -- 保存按钮
    local btnSave, btnSaveMenu = G_addBtn(cell, self.layerNum+1, ccp(9999, 10), getlocal("collect_border_save"), "ac_common_btn3.png", "ac_common_btn4.png", btnHandler, {anchorCcp=ccp(0.5,0), tag=2})
    if acBsjzzzVoApi:isSave() == false and vo.j == self.selectStone.tid then -- 没保存属性
        btnWashMenu:setPositionX(G_SW*0.25)
        btnSaveMenu:setPositionX(G_SW*0.75)
        iconGold3:setPositionX(G_SW*0.25)
        costLb3:setPositionX(iconGold3:getPositionX())
    end
    
end

-- 转置记录
function acBsjzzzDialog:showLogDialog()
    local function requestCallback(logList)
        local sd = acBsjzzzLogDialog:new()
        sd:init(self.layerNum+1,CCSizeMake(530, 700),logList)
    end
    acBsjzzzVoApi:log(requestCallback)
end

function acBsjzzzDialog:updateUI()
    local vo = acBsjzzzVoApi:getAcVo()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acBsjzzzDialog:dispose()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/dimensionalWar/dimensionalWar.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/dimensionalWar/dimensionalWar.pvr.ccz")
    self.layerNum = nil
    self.tv = nil
    self.chooseFlag = nil
    self.selectStone = nil
    self.changeLb = nil
    self.selectAtt = nil
    self.selectAttQuality = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
