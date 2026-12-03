
-- 云春游 上色进度小面板 版本6
acYcyAddColorSD_v6=newSmallDialog:new()
function acYcyAddColorSD_v6:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 536
    nc.dialogHeight = 708--G_getLS(720,750)
    nc.proNodeArr = {}
    nc.selIndex = 1
    return nc
end

function acYcyAddColorSD_v6:refreshContent()
    self.closeCallBack = self.dataTb.callBack
    self.pictureIdx = self.dataTb.travelId
    if self.blackBg then
        self.blackBg:removeFromParentAndCleanup(true)
        self.blackBg = nil
    end

    -- self.contentBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-447), "shipNewUI_content_bg.png", CCRect(5, 5, 1, 1), CCSizeMake(538, 140), {anchorCcp = ccp(0.5,1)})
    self.contentBg = G_addSp(self.bgLayer,ccp(self.dialogWidth/2,self.dialogHeight-427),"ac_ycy_pop_cbg.png",{noTouch = true,anchorCcp = ccp(0.5,1)})

    self.blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth,self.dialogHeight))
    self.blackBg:setAnchorPoint(ccp(0,0))
    self.blackBg:setPosition(ccp(0,0))
    self.blackBg:setOpacity(0)
    self.bgLayer:addChild(self.blackBg)

    local bgWidth = self.blackBg:getContentSize().width
    local bgHeight = self.blackBg:getContentSize().height
    -- local jpgBgSp =CCSprite:create("public/acYcy/acYcy_topBg.png")
    -- jpgBgSp:setAnchorPoint(ccp(0.5,1))
    -- jpgBgSp:setPosition(bgWidth/2,bgHeight - 70)
    -- self.blackBg:addChild(jpgBgSp)

    local acVo = acYcyVoApi:getAcVo()
    local picCfg = acVo.acCfg.pictureList[self.pictureIdx]
    G_addOneEff(self.blackBg,ccp(bgWidth/2,bgHeight - 38), 10, "ac_ycy_eff_pop_h", {anchorCcp = ccp(0.5,1),childNum = 0,delay = 0.1, scale = 1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    -- 图片
    local picStr = "acYcy_v"..acVo.version.."_bPic"..self.pictureIdx..".jpg"
    local colorScheduleStr = getlocal("acYcy_colorSchedule_v"..acVo.version)
    local iconSp=LuaCCSprite:createWithFileName("public/acYcy/"..picStr,function()end)
    iconSp:setAnchorPoint(ccp(0.5,1))
    iconSp:setPosition(bgWidth/2,bgHeight - 50)
    self.blackBg:addChild(iconSp)
    G_addOneEff(self.blackBg,ccp(bgWidth/2,bgHeight - 38), 10, "ac_ycy_eff_pop_q", {anchorCcp = ccp(0.5,1),childNum = 0,delay = 0.1, scale = 1,blendInfo={GL_SRC_ALPHA,GL_ONE}})

  
    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local acCfg = acYcyVoApi:getCfg()
        local rewardTb = FormatItem(acCfg.p1[1].reward, nil, true)
        local tb1 = {}
        tb1.name = getlocal("confirm")
        local titleStr = getlocal("acYcy_addColorReward")
        local descStr = getlocal("acYcy_colorPrompt5")

        if acVo and acVo.version and acVo.version > 1 then
            titleStr = getlocal("acYcy_addColorReward_v"..acVo.version)
            descStr = getlocal("acYcy_colorPrompt6_v"..acVo.version)
        end
        G_showRewardSmallDialog(self.layerNum+1,rewardTb,{tb1},titleStr,nil,descStr)
    end
    local infoItem = GetButtonItem6("adj_icon_record.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,1))
    infoItem:setPosition(self.blackBg:getContentSize().width-30,bgHeight - 376)
    infoItem:setScale(0.8)

    local btnMenu = CCMenu:createWithItem(infoItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.blackBg:addChild(btnMenu)

    local acCfg = acYcyVoApi:getCfg()
    local sliderPosY = bgHeight - 50
    local minNum = 0
    local maxNum = math.min(acCfg.inputLimit,math.floor(acYcyVoApi:getColorPropNum()/acCfg.exchangeNeed))
    self.maxNum = maxNum
    local selectNumTb = {}
    local sliderTb = {}

    local bgSp = CCSprite:createWithSpriteFrameName("ac_ycy_pop_nbg.png");
    bgSp:setAnchorPoint(ccp(0,0.5));
    bgSp:setPosition(51,114);
    self.blackBg:addChild(bgSp);

    local needCostLb = G_addLb(bgSp,getCenterPoint(bgSp),0,20,{anchorCcp = ccp(0.5,0.5)})
    -- 需要消耗的颜料
    -- local needCostLb = GetTTFLabelWrap("",G_getLS(20,16),CCSizeMake((bgWidth-100)/2,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentBottom)

    local selFunc = function(t1,t2,tag)
        if tag == self.selIndex then
            return 
        end
        self.selIndex = tag
        self:refreshSelPro()
    end

    local acVo = acYcyVoApi:getAcVo()
    -- 图片
    local posXTb = G_getIconSequencePosx(2,100,G_getCx(self.contentBg),SizeOfTable(acCfg.colors))
    for k,v in pairs(acCfg.colors) do 
        local bg = G_addSp(self.contentBg,ccp(posXTb[k],81),"iconBg_blue.png",{noTouch = true,scale = 0.78,anchorCcp = ccp(0.5,0.5)})
        local colorIconStr = "acYcy_v"..acVo.version.."_color"..k..".png"
        local icon = G_addSp(bg,getCenterPoint(bg),colorIconStr,{noTouch = true,scale = 1,anchorCcp = ccp(0.5,0.5)})
        local opacity = k == self.selIndex and 255 or 0
        local sel = G_addSp(bg,getCenterPoint(bg),"acYcy_v6_sel.png",{scale = 1 / 0.78,opacity = opacity,tag = k,clickWait = true,callFun = selFunc,layerNum = self.layerNum,anchorCcp = ccp(0.5,0.5)})
        if G_table_contains(picCfg.needColor,v) then
            local tips = G_addSp(bg,ccp(G_getW(bg,true) + 10,G_getH(bg,true) + 10),"acYcy_v6_tips.png",{noTouch = true,scale = 1 / 0.78,anchorCcp = ccp(0.5,0.5)})
        end
        local per = math.min(acYcyVoApi:getTravelOneColorPercent(self.pictureIdx,k), 1)*100
        local proLb = G_addLb(bg,ccp(G_getCx(bg),-8),per.."%",20 / 0.78,{anchorCcp = ccp(0.5,1)})
        self.proNodeArr[k] = {sel = sel,proLb = proLb}
    end

    local prop = FormatItem(acCfg.acPropC)[1]

    local proItem = G_addItem(self.blackBg, self.layerNum, ccp(27.5,114), 40, prop, {isNoBg = true,anchorCcp=ccp(0.5,0.5),touchNum=6,isShowNum=false})
    -- proItem:setOpacity(0)

    local colorPropNumLb = G_addLb(self.blackBg,ccp(G_getPx(proItem),G_getPy(proItem) - 20),acYcyVoApi:getColorPropNum(),18,{anchorCcp = ccp(0.5,1)})
    colorPropNumLb:setAnchorPoint(ccp(0.5,1))
    self.colorPropNumLb = colorPropNumLb
    
    -- local sliderBgSp = CCSprite:createWithSpriteFrameName("proBar_n2.png")
    -- -- sliderBgSp:setScale(0.74)
    -- sliderBgSp:setAnchorPoint(ccp(0.5,0))
    -- sliderBgSp:setPosition(bgWidth/2 - 35,124)
    -- self.blackBg:addChild(sliderBgSp)
    -- sliderBgSp:setOpacity(0)

    -- 滑动条
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        needCostLb:setString(count)
    end

    local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg.png")
    local spPr =CCSprite:createWithSpriteFrameName("newUI_pro.png")
    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-6)
    slider:setIsSallow(true)
    slider:setMinimumValue(minNum)    
    slider:setMaximumValue(maxNum)
    slider:setValue(0)
    slider:setPosition(ccp(340,114))--getCenterPoint(sliderBgSp)
    self.blackBg:addChild(slider)
    slider:setScaleX(0.83)
    self.slider = slider

    local function maxHandler()
        PlayEffect(audioCfg.mouseClick)
        if slider:getValue()< self.maxNum then
            slider:setValue(slider:getValue()+1)
            local num = math.floor(slider:getValue())
            if num > self.maxNum then
                num = self.maxNum
            end
            needCostLb:setString(num)
        end
    end
    local maxItem=GetButtonItem6("newUI_plusBtn.png",maxHandler)
    maxItem:setAnchorPoint(ccp(1,0.5))
    maxItem:setPosition(self.dialogWidth - 11,116)
    local function minHandler()
        PlayEffect(audioCfg.mouseClick)
        if math.floor(slider:getValue()) > minNum then
            slider:setValue(slider:getValue()-1)
            local num = math.floor(slider:getValue())
            if num <= minNum then
                num = minNum
            end
            needCostLb:setString(num)
        end
    end
    local minItem=GetButtonItem6("newUI_minBtn.png",minHandler)
    minItem:setAnchorPoint(ccp(0,0.5))
    minItem:setPosition(161,maxItem:getPositionY())

    local sliderMenu = CCMenu:createWithItem(maxItem)
    sliderMenu:addChild(minItem)
    sliderMenu:setPosition(0,0)
    sliderMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.blackBg:addChild(sliderMenu)

    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if acYcyVoApi:checkHasAlliance()==false then
            do return end
        end
        local needPropNum = math.floor(slider:getValue())
        local hasWrongColor = false
        local colorPrompt1Str = getlocal("acYcy_colorPrompt1_v"..acVo.version)
        local colorPrompt3Str = getlocal("acYcy_colorPrompt3_v"..acVo.version)
        local colorPrompt2Str = getlocal("acYcy_colorPrompt2_v"..acVo.version,{needPropNum,colorNum})
        local colorPrompt4Str = getlocal("acYcy_colorPrompt4_v"..acVo.version,{acCfg.memberLimit})
        local needColor = picCfg.needColor
        if not G_table_contains(needColor,self.selIndex)  and needPropNum > 0 then
            hasWrongColor = true
        end
        if needPropNum<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),colorPrompt1Str,28)
            do return end
        end
        if acYcyVoApi:getColorPropNum()<needPropNum then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),colorPrompt3Str,28)
            do return end
        end
        local function confirm()
            local function requestCallBack(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    local retData = sData.data.ycy
                    if retData then
                        self.upgradeFlag = true
                        acYcyVoApi:updateData(retData)
                        if retData.reward then
                            local tb1 = {}
                            tb1.name = getlocal("confirm")
                            local titleStr = getlocal("activity_wheelFortune4_reward")
                            local descStr = getlocal("acYcy_addColorDesc2_v"..acVo.version,{needPropNum})
                            local rewardTb = FormatItem(retData.reward)
                            -- for k,v in pairs(rewardTb) do
                            --     G_addPlayerAward(v.type,v.key,v.id,v.num)
                            -- end
                            G_showRewardSmallDialog(self.layerNum+1,rewardTb,{tb1},titleStr,descStr)
                        end
                        self:refreshUI()
                    end
                end
            end
            for i = 1, 5 do
                if i == self.selIndex then
                    selectNumTb[i] = needPropNum
                else
                    selectNumTb[i] = 0
                end                
            end
            socketHelper:ycy_addColor(requestCallBack,self.pictureIdx,selectNumTb)
        end
        local function confirm2()
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),colorPrompt2Str,nil,self.layerNum+1)
        end
        if acYcyVoApi:checkAddColorValid()==false then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm2,getlocal("dialog_title_prompt"),colorPrompt4Str,nil,self.layerNum+1)
        elseif hasWrongColor then   --颜色不对的时候给个提示
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm2,getlocal("dialog_title_prompt"),getlocal("acYcy_colorPrompt6_v"..acVo.version),nil,self.layerNum+1)
        else
            confirm2()
        end
    end
  
    local addColorBtnStr = getlocal("acYcy_addColor_v"..acVo.version)
    local sureItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",sureHandler,nil,addColorBtnStr,G_getLS(24,19))
    sureItem:setAnchorPoint(ccp(0.5,0))
    sureItem:setPosition(bgWidth/2,29)
    -- sureItem:setScale(0.7)

    local btnMenu = CCMenu:createWithItem(sureItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.blackBg:addChild(btnMenu)
end

function acYcyAddColorSD_v6:closeNew()
    if self.closeCallBack and self.upgradeFlag==true then
        self.closeCallBack()
    end
    self:close()
end

function acYcyAddColorSD_v6:refreshUI()
    local acCfg = acYcyVoApi:getCfg()
    self.maxNum = math.min(acCfg.inputLimit,math.floor(acYcyVoApi:getColorPropNum()/acCfg.exchangeNeed))
    self.slider:setMaximumValue(self.maxNum)
    self.slider:setValue(0)
    self:refreshSelPro()
    self.colorPropNumLb:setString(acYcyVoApi:getColorPropNum())
end

function acYcyAddColorSD_v6:refreshSelPro()
    for k, v in pairs(self.proNodeArr) do
        if v.sel then
            local per = math.min(acYcyVoApi:getTravelOneColorPercent(self.pictureIdx,k), 1)*100
            v.sel:setOpacity(k == self.selIndex and 255 or 0)
            v.proLb:setString(per.."%")
        end
    end
end

function acYcyAddColorSD_v6:dispose()
    local acVo = acYcyVoApi:getAcVo()
    local picStr = "acYcy_v"..acVo.version.."_bPic"..self.pictureIdx..".jpg"
    G_rj("public/acYcy/"..picStr)
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    self = nil
end




