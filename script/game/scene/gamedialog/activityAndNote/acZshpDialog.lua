--钻石花牌
acZshpDialog = commonDialog:new()

function acZshpDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil 
    self.allcards = {}
    self.allEff = {}
    self.setWaitTime = nil
    G_ap("public/acZshp/acZshp")
    G_ap("public/acZshp/acZshpEff")
    return nc
end 

function acZshpDialog:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.zshp then
            acZshpVoApi:updateData(sData.data.zshp)
            self:initTitle()
        end
    end
    socketHelper:zshp_refresh(realSwitchSubTab)
end

function acZshpDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    local vo = acZshpVoApi:getAcVo()
    local cfg = vo.acCfg
    self.setWaitTime = 0
    -- 顶上的banner
    local bkg = G_addSp_noPlist(self.bgLayer, "public/acZshp/ac_zshp_bg.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80), {anchorCcp=ccp(0.5,1), childNum=1})
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height

    -- 添加描述文本 
    G_addWrapLb(bkg, ccp(20, bkgH - 70), getlocal("ac_zshp_des1"), G_getLS(22, 20), 500, {fColor=ccc3(255, 232, 186), anchorCcp=ccp(0,1), lbType = "left", childNum=0})
    local lb1 = G_addWrapLb(bkg, ccp(20, bkgH - 115), getlocal("ac_zshp_des2"), G_getLS(22, 20), 0, {fColor=ccc3(255, 232, 186), anchorCcp=ccp(0,1), lbType = "left", childNum=0})
    local numstr = cfg.maxz
    --添加数字图片
    numpsr = self:setNumPicture(false, numstr, "ac_zshp_num_", 55,false)
    numpsr:setAnchorPoint(ccp(0,1))
    
    local nodeWidth = (string.len(numstr) + 2) *45 / 2
    numpsr:setPosition(ccp(lb1:getContentSize().width, bkgH - 135))
    numpsr:setScale(0.7)
    bkg:addChild(numpsr,1)
    local lb2 = G_addWrapLb(bkg, ccp(20, bkgH - 160), getlocal("ac_zshp_des3"), G_getLS(22, 20), 0, {fColor=ccc3(255, 232, 186), anchorCcp=ccp(0,1), lbType = "left", childNum=0})
    G_addWrapLb(bkg, ccp(20 + lb2:getContentSize().width, bkgH - 160), getlocal(cfg.lnumlimit), G_getLS(26, 22), 0, {anchorCcp=ccp(0,1), lbType = "left", childNum=0})

    

    -- 活动时间
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),22)
	acLabel:setAnchorPoint(ccp(0.5, 1))
	acLabel:setPosition(bkgW/2, bkgH -5)
    bkg:addChild(acLabel)

    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
	local timeLabel = GetTTFLabel(timeStr,22)
    timeLabel:setAnchorPoint(ccp(0.5,1))
	timeLabel:setPosition(ccp(bkgW/2, bkgH - 30))
    bkg:addChild(timeLabel)
    local tbstr = cfg.poolzs
    G_addInfoBtn(bkg, self.layerNum, ccp(G_getW(bkg) - 25, G_getH(bkg) - 35), 7, "ac_zshp_info", {childNum=10, anchorCcp=ccp(1, 0.5), paramTb={{}, {}, {}, {tbstr}, {}, {}, {}}})
    --添加一个装饰
    G_addSp(self.bgLayer, ccp(- 20 , 110), "ac_zshp_other.png", {anchorCcp=ccp(0, 0), childNum=2})
    local postab = {{114, 927}, {316, 962}, {523, 922}, {213, 627}, {439, 621}}
    for i = 1, 5 do
        local function cliclcall()
            if self:checkCardClickEnable() == false then
                do
                    return
                end
            else
                self.setWaitTime = G_getCurDeviceMillTime()
            end
            if vo.status ~= 1 then
                return
            end
            if #vo.seq == 3 and vo.gemPai ~= 1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zshp_rebegin_tips5"),28)
                return
            end
            if vo.curr[i][2] ~= 1 then
                local function selectCallBack(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.zshp then
                        local function effcallBack()
                            acZshpVoApi:updateData(sData.data.zshp)
                            local sp = "ac_zshp_card_low.png"
                            if #vo.seq > 3 then
                                sp = "ac_zshp_card_high.png"
                            end
                            local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sp)
                            if frame then
                                self.allcards[i]:setDisplayFrame(frame)
                            end
                            local numstr = vo.curr[i][1] * 10 
                            numstr = numstr * 10
                            --添加数字图片
                            numpsr = self:setNumPicture(true, numstr, "ac_zshp_card_num_", 55,true)
                            numpsr:setAnchorPoint(ccp(0.5,0.5))
                            local nodeWidth = (string.len(numstr) + 2) *45 / 2
                            numpsr:setPosition(ccp(self.allcards[i]:getContentSize().width/2 - nodeWidth, self.allcards[i]:getContentSize().height / 2))
                            self.allcards[i]:addChild(numpsr,1)
                            local fixpeff  = G_addOneEffRotation(self.allcards[i], ccp(self.allcards[i]:getContentSize().width/2, self.allcards[i]:getContentSize().height/2), 9, "ac_zshp_card_flip_",{delay=0.1, scale = 2.0, isOne = true, isblend=false},nil, 1.2)

                            self.allEff[i]:setVisible(true)
                            if #vo.seq == 4 then
                                self.allEff[i]:setVisible(false)
                            end
                            self:addbottom()
                        end
                        local rotb= {10, -10, 10, -10, 20}
                        local delayTime = CCDelayTime:create(0.5)
                        local scaletto1 = CCScaleTo:create(0.3,0.1,0.7)
                        local scaleto2 =  CCScaleTo:create(0.2,0.7,0.7)
                        local acArr=CCArray:create()
                        acArr:addObject(delayTime)
                        acArr:addObject(scaletto1)
                        acArr:addObject(scaleto2)
                        local seq=CCSequence:create(acArr)
                        self.allcards[i]:runAction(seq)
                        self.allEff[i]:removeFromParentAndCleanup(true)
                        local effspfire  = G_addOneEffRotation(self.allcards[i], ccp(self.allcards[i]:getContentSize().width/2, self.allcards[i]:getContentSize().height/2), 10, "ac_zshp_card_nor_",{delay=0.1, scale = 2.0, isblend=false},nil, 1.2)
                        self.allEff[i] = effspfire
                        self.allEff[i]:setVisible(false)
                        if #vo.seq == 4 then
                            self.allEff[i]:setVisible(false)
                        end
                        G_addOneEffRotation(self.allcards[i], ccp(self.allcards[i]:getContentSize().width/2, self.allcards[i]:getContentSize().height/2), 10, "ac_zshp_sel_",{delay=0.1,  isOne = true, scale = 2.0, isblend=false},nil, 1.2)
                        local function addfire()
                            if #vo.seq == 3 then
                                if vo.gemPai ~= 1 then
                                    for i =1, 5 do
                                        if (vo.seq[1] ~=nil and vo.seq[1] ~= i) and (vo.seq[2] ~=nil and vo.seq[2] ~= i) and (vo.seq[3] ~=nil and vo.seq[3] ~= i)then
                                            self.allEff[i]:setVisible(false)
                                        end 
                                    end
                                end
                                G_addOneEff(self.bgLayer, ccp(160, 202), 10, "ac_zshp_card_fire_", {anchorCcp = ccp(0.5,0), isOne = true, delay = 0.1, scale = 2, childNum=3,isblend=false})
                                G_addOneEff(self.bgLayer, ccp(480, 202), 10, "ac_zshp_card_fire_", {anchorCcp = ccp(0.5,0),isOne = true,delay = 0.1, scale = 2, childNum=3,isblend=false})
                                G_addOneEff(self.bgLayer, ccp(160, G_VisibleSizeHeight - 320), 10, "ac_zshp_card_fire_", {anchorCcp = ccp(0.5,0),isOne = true,delay = 0.1, scale = 2, childNum=3,isblend=false})
                                G_addOneEff(self.bgLayer, ccp(480, G_VisibleSizeHeight - 320), 10, "ac_zshp_card_fire_", {anchorCcp = ccp(0.5,0),isOne = true,delay = 0.1, scale = 2, childNum=3,isblend=false})                        
                                local fire = LuaCCScale9Sprite:createWithSpriteFrameName("ac_zshp_fire_bg.png", CCRect(79,79, 2, 2), function()end)
                                fire:setAnchorPoint(ccp(0.5,0))
                                fire:setPosition(ccp(G_VisibleSizeWidth*0.5, 210))
                                fire:setContentSize(CCSize(640, G_VisibleSizeHeight - 490))
                                fire:setTouchPriority(-(self.layerNum-1)*20-1)
                                self.bgLayer:addChild(fire , 7)
                                fire:runAction(CCFadeOut:create(2.0))
                            end

                            if #vo.seq == 5 then 
                                local maxtb = self:getThreenummax()
                                for i =1, 5 do
                                    self.allEff[i]:setVisible(false)
                                    if (maxtb[1] == i) or(maxtb[2] == i) or  (maxtb[3] == i) then
                                        self.allEff[i]:setVisible(true)
                                    end 
                                end
                                G_addOneEff(self.bgLayer, ccp(160, 202), 10, "ac_zshp_card_fire_", {anchorCcp = ccp(0.5,0), isOne = true, delay = 0.1, scale = 2, childNum=3,isblend=false})
                                local firesp1 = G_addOneEff(self.bgLayer, ccp(480, 202), 10, "ac_zshp_card_fire_", {anchorCcp = ccp(0.5,0),isOne = true,delay = 0.1, scale = 2, childNum=3,isblend=false})
                                firesp1:setFlipX(true)
                                G_addOneEff(self.bgLayer, ccp(160, G_VisibleSizeHeight - 320), 10, "ac_zshp_card_fire_", {anchorCcp = ccp(0.5,0),isOne = true,delay = 0.1, scale = 2, childNum=3,isblend=false})
                                local firesp2 = G_addOneEff(self.bgLayer, ccp(480, G_VisibleSizeHeight - 320), 10, "ac_zshp_card_fire_", {anchorCcp = ccp(0.5,0),isOne = true,delay = 0.1, scale = 2, childNum=3,isblend=false})                        
                                firesp2:setFlipX(true)
                                local fire = LuaCCScale9Sprite:createWithSpriteFrameName("ac_zshp_fire_bg.png", CCRect(79,79, 2, 2), function()end)
                                fire:setAnchorPoint(ccp(0.5,0))
                                fire:setPosition(ccp(G_VisibleSizeWidth*0.5, 210))
                                fire:setContentSize(CCSize(640, G_VisibleSizeHeight - 490))
                                fire:setTouchPriority(-(self.layerNum-1)*20-1)
                                self.bgLayer:addChild(fire , 7)
                                fire:runAction(CCFadeOut:create(2.0))
                            end
                        end

                        local callFunc1=CCCallFuncN:create(effcallBack)
                        local delay=CCDelayTime:create(0.8)
                        local callFunc2=CCCallFuncN:create(addfire)
                        local delay1=CCDelayTime:create(0.2)
                        local acArr=CCArray:create()
                        acArr:addObject(delay)
                        acArr:addObject(callFunc1)
                        acArr:addObject(delay1)
                        acArr:addObject(callFunc2)
                        local seq=CCSequence:create(acArr)
                        self.allEff[i]:runAction(seq)

                    end
                end
                socketHelper:zshp_flipcard(selectCallBack, i)
            end
        end
        local spName = "ac_zshp_card_close.png"
        if vo.curr[i][2] == 1 then
            if vo.seq[4] ~=nil and vo.seq[4] == i then
                spName = "ac_zshp_card_high.png"
            elseif vo.seq[5] ~=nil and vo.seq[5] == i then
                spName = "ac_zshp_card_high.png"
            elseif vo.seq[1] ~=nil and vo.seq[1] == i then
                spName = "ac_zshp_card_low.png"
            elseif vo.seq[2] ~=nil and vo.seq[2] == i then
                spName = "ac_zshp_card_low.png"
            elseif vo.seq[3] ~=nil and vo.seq[3] == i then
                spName = "ac_zshp_card_low.png"
            end
        end
        local card = G_addBtn(bkg, self.layerNum, ccp(postab[i][1], postab[i][2]), "", spName, spName, cliclcall, {anchorCcp=ccp(0.5,0.5), scale = 0.7})
        card:setOpacity(0)
        local cardreal = G_addSp(bkg, ccp(postab[i][1], postab[i][2]), spName, {anchorCcp=ccp(0.5, 0.5),childNum=2, scale = 0.7})
        self.allcards[i] = cardreal
       
        local numspr
        if vo.curr[i][2] == 1 then
            local numstr = vo.curr[i][1] * 10 
            numstr = numstr * 10
            --添加数字图片
            numpsr = self:setNumPicture(true, numstr, "ac_zshp_card_num_", 55,true)
            numpsr:setAnchorPoint(ccp(0.5,0.5))
            local nodeWidth = (string.len(numstr) + 2) *45 / 2
            numpsr:setPosition(ccp(cardreal:getContentSize().width/2 - nodeWidth, cardreal:getContentSize().height / 2))
            cardreal:addChild(numpsr,1)
        end
        if i == 1 then
            card:setRotation(10)
            cardreal:setRotation(10)
            if numspr ~= nil then
                numpsr:setRotation(10)
            end
        elseif i ==2 then
            card:setRotation(-10)
            cardreal:setRotation(-10)
            if numspr ~= nil then
                numpsr:setRotation(-10)
            end
        elseif i == 3 then
            card:setRotation(10)
            cardreal:setRotation(10)
            if numspr ~= nil then
                numpsr:setRotation(10)
            end
        elseif i == 4 then
            card:setRotation(- 10)
            cardreal:setRotation(-10)
            if numspr ~= nil then
                numpsr:setRotation(-10)
            end
        elseif i == 5 then
            card:setRotation(20)
            cardreal:setRotation(20)
            if numspr ~= nil then
                numpsr:setRotation(20)
            end
        end
        local rotb= {10, -10, 10, -10, 20}
        -- 添加特效 
        local effname = "ac_zshp_sel_"
        if vo.curr[i][2] == 1 then
            effname = "ac_zshp_card_nor_"
        end
        local effsp  = G_addOneEffRotation(cardreal, ccp(cardreal:getContentSize().width/2, cardreal:getContentSize().height/2), 10, effname,{delay=0.1, scale = 2.0, isblend=false},nil, 1.2)
        self.allEff[i] = effsp
    end 
    if #vo.seq == 3 then
        if vo.gemPai ~= 1 then
            for i =1, 5 do
                self.allEff[i]:setVisible(false)
                if vo.seq[1] ~=nil and vo.seq[1] == i then
                    self.allEff[i]:setVisible(true)
                elseif vo.seq[2] ~=nil and vo.seq[2] == i then
                    self.allEff[i]:setVisible(true)
                elseif vo.seq[3] ~=nil and vo.seq[3] == i then
                    self.allEff[i]:setVisible(true)
                end 
            end
        end
    end
    if #vo.seq == 5 then 
        local maxtb = self:getThreenummax()
        for i =1, 5 do
            self.allEff[i]:setVisible(false)
            if (maxtb[1] == i) or (maxtb[2] == i) or  (maxtb[3] == i) then
                self.allEff[i]:setVisible(true)
            end 
        end
    end
    if #vo.seq == 4 then 
        self.allEff[vo.seq[4]]:setVisible(false)
    end
    if  vo.status ~= 1 then
        for i = 1, 5 do    
            self.allEff[i]:setVisible(false)
        end
    end

    --添加蒙版
    self.mask = LuaCCScale9Sprite:createWithSpriteFrameName("ac_zshp_mengban.png", CCRect(26,84, 2, 2), function()end)
    self.mask:setAnchorPoint(ccp(0.5,0))
    self.mask:setPosition(ccp(G_VisibleSizeWidth*0.5, 202))
    self.mask:setContentSize(CCSize(640, G_VisibleSizeHeight - 490))
    self.mask:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(self.mask , 7)
    G_addWrapLb(self.mask, ccp(self.mask:getContentSize().width/2, self.mask:getContentSize().height/2), getlocal("ac_zshp_luck"), G_getLS(26, 22), 550, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(255, 232, 186),lbType = "center", childNum=0})

    -- 底部底板

    self.bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_zshp_bottom_bg.png", CCRect(10,102, 1, 2), function()end)
    self.bottomBg:setPosition(ccp(G_VisibleSizeWidth*0.5, 103))
    self.bottomBg:setContentSize(CCSize(640, 206))
    self.bottomBg:setOpacity(0)
    self.bottomBg:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(self.bottomBg , 2)
    self:addbottom()
end

function acZshpDialog:addbottom()
    local vo = acZshpVoApi:getAcVo()
    local cfg = vo.acCfg
    if vo.status == 1 then
        self.mask:setVisible(false)
    else
        self.mask:setVisible(true)
    end
    self.bottomBg:removeAllChildrenWithCleanup(true)
    local downNode = LuaCCScale9Sprite:createWithSpriteFrameName("ac_zshp_bottom_bg.png", CCRect(10,102, 1, 2),function()end)
    downNode:setPosition(ccp(self.bottomBg:getContentSize().width / 2, self.bottomBg:getContentSize().height / 2))
    downNode:setContentSize(CCSize(640, 206))
    self.bottomBg:addChild(downNode)
    if #vo.seq >= 3 and #vo.seq <= 4 and vo.chargeGem <= 0 then -- 翻了三张牌没充钱
        if vo.gemPai ==1 then
            --去充值  重新开始 三个百分位
            self:addthreeNum()
            local function chargeCallback()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                G_closeAllCommonDialog()
                local laylerNum = 25
                vipVoApi:showRechargeDialog(laylerNum)
            end
            local selbtn = G_addBtn(self.bottomBg, self.layerNum, ccp(320,50), getlocal("ac_zshp_charge"), "newUI_btn2.png", "newUI_btn2.png", chargeCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2}) 
               
            local function beginCallback()
                if vo.fnunlimit <= 0 then                          
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zshp_rebegin_tips1"),28)
                elseif vo.cnumlimit <= 0 then    
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zshp_rebegin_tips2"),28)
                else
                    local function rechargeSureCallBack()
                        local function rebegincmdCallBack(fn, data)
                            local ret, sData = base:checkServerData(data)
                            if ret == true and sData.data.zshp then
                                acZshpVoApi:updateData(sData.data.zshp)
                                self:refreshCard()
                                self:reAddEff()
                                self:addbottom()
                            end
                        end
                        socketHelper:zshp_rebegin(rebegincmdCallBack)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rechargeSureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_zshp_rebegin_tips3"),nil,self.layerNum+1)
                end
            end
            local rebeginbtn =  G_addBtn(self.bottomBg, self.layerNum, ccp(550,50), getlocal("ac_zshp_rebegin"), "newUI_btn2.png", "newUI_btn2.png", beginCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})    
            G_addWrapLb(self.bottomBg, ccp(550, 105), getlocal("ac_zshp_tips_2", {vo.fnunlimit}), G_getLS(20, 16), 150, {anchorCcp=ccp(0.5,0.5), lbType = "center", childNum=0})
        else
          --去充值 再翻两张 重新开始 三个百分位
            self:addthreeNum()
            local function chargeCallback()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                G_closeAllCommonDialog()
                local laylerNum = 25
                vipVoApi:showRechargeDialog(laylerNum)
            end
            local selbtn = G_addBtn(self.bottomBg, self.layerNum, ccp(320,50), getlocal("ac_zshp_charge"), "newUI_btn2.png", "newUI_btn2.png", chargeCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2}) 
                    
            local function beginCallback()
                if vo.fnunlimit <= 0 then                          
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zshp_rebegin_tips1"),28)
                elseif vo.cnumlimit <= 0 then    
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zshp_rebegin_tips2"),28)
                else
                    local function rechargeSureCallBack()
                        local function rebegincmdCallBack(fn, data)
                            local ret, sData = base:checkServerData(data)
                            if ret == true and sData.data.zshp then
                                acZshpVoApi:updateData(sData.data.zshp)
                                self:refreshCard()
                                self:reAddEff()
                                self:addbottom()
                            end
                        end
                        socketHelper:zshp_rebegin(rebegincmdCallBack)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rechargeSureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_zshp_rebegin_tips3"),nil,self.layerNum+1)
                end
            end
            local rebeginbtn =  G_addBtn(self.bottomBg, self.layerNum, ccp(550,50), getlocal("ac_zshp_rebegin"), "newUI_btn2.png", "newUI_btn2.png", beginCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})    
            G_addWrapLb(self.bottomBg, ccp(550, 105), getlocal("ac_zshp_tips_2", {vo.fnunlimit}), G_getLS(20, 16), 150, {anchorCcp=ccp(0.5,0.5), lbType = "center", childNum=0})

            local function buyCallback()
                    local function rechargeSureCallBack()
                        local function buycmdCallBack(fn, data)
                            local ret, sData = base:checkServerData(data)
                            if ret == true and sData.data.zshp then
                                acZshpVoApi:updateData(sData.data.zshp)
                                if vo.gemPai == 1 then
                                    for i =1, 5 do
                                        if (vo.seq[1] ~=nil and vo.seq[1] ~= i) and (vo.seq[2] ~=nil and vo.seq[2] ~= i) and (vo.seq[3] ~=nil and vo.seq[3] ~= i)then
                                            self.allEff[i]:setVisible(true)
                                        end 
                                    end
                                end
                                playerVoApi:setGems(playerVoApi:getGems() - cfg.gem)
                                self:addbottom()
                            end
                        end
                        socketHelper:zshp_buycards(buycmdCallBack)
                    end
                    local function sureCallBack()
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime = G_getCurDeviceMillTime()
                        end
                        G_closeAllCommonDialog()
                        local laylerNum = 25
                        vipVoApi:showRechargeDialog(laylerNum)
    
                    end
                    if playerVo.gems < cfg.gem then
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_xrqd_lab24",{cfg.gem}),nil,self.layerNum+1)
                    else
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rechargeSureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_hhjj_lb16",{cfg.gem}),nil,self.layerNum+1)
                    end
            end
            local buybtn =  G_addBtn(self.bottomBg, self.layerNum, ccp(100,50), getlocal("ac_zshp_buy"), "newUI_btn2.png", "newUI_btn2.png", buyCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})   
            G_addSp(self.bottomBg, ccp(80, 105), "IconGold.png", {anchorCcp=ccp(0.5, 0.5),childNum=2})
            G_addWrapLb(self.bottomBg, ccp(100, 105), getlocal(cfg.gem), G_getLS(20, 18), 150, {anchorCcp=ccp(0,0.5), lbType = "left", childNum=0})

        end

    elseif #vo.seq >= 3 and #vo.seq <= 4 and vo.chargeGem > 0 then -- 翻了三张并且充钱了 
        if  vo.gemPai ==1 then
            --领取  重新开始 4个百分位
            self:addFourNum()
            local function chargeCallback()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                local function recieveCallBack(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.zshp then
                        local numtb = self:getThreenum()
                        local total = numtb[1] * 100 + numtb[2] * 100 + numtb[3] *100
                        local rd = {u={{gems=math.ceil(vo.chargeGem * total / 100),index=1}}}
                        FormatItem2(rd, false ,true)
                        playerVoApi:setGems(playerVoApi:getGems() + math.ceil(vo.chargeGem * total / 100))
                        acZshpVoApi:updateData(sData.data.zshp) 
                        self:refreshCard()
                        self:reAddEff()
                        self:addbottom()
                    end
                end
                socketHelper:zshp_getGems(recieveCallBack)
            end
            local selbtn = G_addBtn(self.bottomBg, self.layerNum, ccp(320,50), getlocal("ac_zshp_get"), "newUI_btn2.png", "newUI_btn2.png", chargeCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2}) 
            local numtb = self:getThreenum()
            local total = numtb[1] * 100 + numtb[2] * 100 + numtb[3] * 100
            G_addWrapLb(self.bottomBg, ccp(300, 120), getlocal("ac_zshp_canget"), G_getLS(20, 18), 300, {anchorCcp=ccp(1,0.5), lbType = "right", childNum=0})
            G_addSp(self.bottomBg, ccp(320, 120), "IconGold.png", {anchorCcp=ccp(0.5, 0.5),childNum=2})
            G_addWrapLb(self.bottomBg, ccp(330, 120), getlocal(math.ceil(vo.chargeGem * total / 100)), G_getLS(20, 18), 150, {anchorCcp=ccp(0,0.5), fColor=ccc3(255, 232, 186), lbType = "left", childNum=0})
            local nestgems = self:getNextGems()
            if nestgems > 0 then
                G_addWrapLb(self.bottomBg, ccp(330, 215), getlocal("ac_zshp_getmore", {nestgems,(math.ceil(nestgems*total / 100)) - (math.ceil(vo.chargeGem * total / 100))}), G_getLS(20, 18), 580, {anchorCcp=ccp(0.5,0.5), lbType = "center", childNum=0})
            end
            local function beginCallback()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                if vo.fnunlimit <= 0 then                          
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zshp_rebegin_tips1"),28)
                elseif vo.cnumlimit <= 0 then    
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zshp_rebegin_tips2"),28)
                else
                    local function rechargeSureCallBack()
                        local function rebegincmdCallBack(fn, data)
                            local ret, sData = base:checkServerData(data)
                            if ret == true and sData.data.zshp then
                                acZshpVoApi:updateData(sData.data.zshp)
                                self:refreshCard()
                                self:reAddEff()
                                self:addbottom()
                            end
                        end
                        socketHelper:zshp_rebegin(rebegincmdCallBack)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rechargeSureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_zshp_rebegin_tips4"),nil,self.layerNum+1)
                end
            end
            local rebeginbtn =  G_addBtn(self.bottomBg, self.layerNum, ccp(550,50), getlocal("ac_zshp_rebegin"), "newUI_btn2.png", "newUI_btn2.png", beginCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})    
            G_addWrapLb(self.bottomBg, ccp(550, 105), getlocal("ac_zshp_tips_2", {vo.fnunlimit}), G_getLS(20, 16), 150, {anchorCcp=ccp(0.5,0.5), lbType = "center", childNum=0})

        else
            self:addFourNum()
                --领取 再翻两张 重新开始 4个百分位
                local function chargeCallback()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    local function recieveCallBack(fn, data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true and sData.data.zshp then
                            local numtb = self:getThreenum()
                            local total = numtb[1] * 100 + numtb[2] * 100 + numtb[3] *100
                            local rd = {u={{gems=math.ceil(vo.chargeGem * total / 100),index=1}}}
                            FormatItem2(rd, false ,true)
                            playerVoApi:setGems(playerVoApi:getGems() + math.ceil(vo.chargeGem * total / 100))
                            acZshpVoApi:updateData(sData.data.zshp)
                            self:refreshCard()
                            self:reAddEff()
                            self:addbottom()
                        end
                    end
                    socketHelper:zshp_getGems(recieveCallBack)
                end
            local selbtn = G_addBtn(self.bottomBg, self.layerNum, ccp(320,50), getlocal("ac_zshp_get"), "newUI_btn2.png", "newUI_btn2.png", chargeCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2}) 
            local numtb = self:getThreenum()
            local total = numtb[1]* 100 + numtb[2]*100 + numtb[3]*100
            G_addWrapLb(self.bottomBg, ccp(300, 120), getlocal("ac_zshp_canget"), G_getLS(20, 18), 300, {anchorCcp=ccp(1,0.5), lbType = "right", childNum=0})
            G_addSp(self.bottomBg, ccp(320, 120), "IconGold.png", {anchorCcp=ccp(0.5, 0.5),childNum=2})
            G_addWrapLb(self.bottomBg, ccp(330, 120), getlocal(math.ceil(vo.chargeGem * total/ 100)), G_getLS(20, 18), 150, {anchorCcp=ccp(0,0.5), fColor=ccc3(255, 232, 186), lbType = "left", childNum=0})
            local nestgems = self:getNextGems()
            if nestgems > 0 then
                G_addWrapLb(self.bottomBg, ccp(330, 215), getlocal("ac_zshp_getmore", {nestgems,(math.ceil(nestgems*total / 100)) - (math.ceil(vo.chargeGem * total / 100))}), G_getLS(20, 18), 580, {anchorCcp=ccp(0.5,0.5), lbType = "center", childNum=0})
            end           
            local function beginCallback()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                if vo.fnunlimit <= 0 then                          
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zshp_rebegin_tips1"),28)
                elseif vo.cnumlimit <= 0 then    
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zshp_rebegin_tips2"),28)
                else
                    local function rechargeSureCallBack()
                        local function rebegincmdCallBack(fn, data)
                            local ret, sData = base:checkServerData(data)
                            if ret == true and sData.data.zshp then
                                acZshpVoApi:updateData(sData.data.zshp)
                                self:refreshCard()
                                self:reAddEff()
                                self:addbottom()
                            end
                        end
                        socketHelper:zshp_rebegin(rebegincmdCallBack)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rechargeSureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_zshp_rebegin_tips4"),nil,self.layerNum+1)
                end
            end
            local rebeginbtn =  G_addBtn(self.bottomBg, self.layerNum, ccp(550,50), getlocal("ac_zshp_rebegin"), "newUI_btn2.png", "newUI_btn2.png", beginCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})    
            G_addWrapLb(self.bottomBg, ccp(550, 105), getlocal("ac_zshp_tips_2", {vo.fnunlimit}), G_getLS(20, 16), 150, {anchorCcp=ccp(0.5,0.5), lbType = "center", childNum=0})

            local function buyCallback()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                local function rechargeSureCallBack()
                    local function buycmdCallBack(fn, data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true and sData.data.zshp then
                            acZshpVoApi:updateData(sData.data.zshp)
                            if vo.gemPai == 1 then
                                for i =1, 5 do
                                    if (vo.seq[1] ~=nil and vo.seq[1] ~= i) and (vo.seq[2] ~=nil and vo.seq[2] ~= i) and (vo.seq[3] ~=nil and vo.seq[3] ~= i)then
                                        self.allEff[i]:setVisible(true)
                                    end 
                                end
                            end
                            playerVoApi:setGems(playerVoApi:getGems() - cfg.gem)
                            self:addbottom()
                        end
                    end
                    socketHelper:zshp_buycards(buycmdCallBack)
                end
                local function sureCallBack()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    G_closeAllCommonDialog()
                    local laylerNum = 25
                    vipVoApi:showRechargeDialog(laylerNum)

                end
                if playerVo.gems < cfg.gem then
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_xrqd_lab24",{cfg.gem}),nil,self.layerNum+1)
                else
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rechargeSureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_hhjj_lb16",{cfg.gem}),nil,self.layerNum+1)
                end
            end
            local buybtn =  G_addBtn(self.bottomBg, self.layerNum, ccp(100,50), getlocal("ac_zshp_buy"), "newUI_btn2.png", "newUI_btn2.png", buyCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})    
            G_addSp(self.bottomBg, ccp(80, 105), "IconGold.png", {anchorCcp=ccp(0.5, 0.5),childNum=2})
            G_addWrapLb(self.bottomBg, ccp(100, 105), getlocal(cfg.gem), G_getLS(20, 18), 150, {anchorCcp=ccp(0,0.5), lbType = "left", childNum=0})

        end
    elseif #vo.seq == 5 then
        if vo.chargeGem <= 0 then
            -- 去充值 从新开始
            self:addthreeNum()
            local function chargeCallback()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                G_closeAllCommonDialog()
                local laylerNum = 25
                vipVoApi:showRechargeDialog(laylerNum)
            end
            local selbtn = G_addBtn(self.bottomBg, self.layerNum, ccp(320,50), getlocal("ac_zshp_charge"), "newUI_btn2.png", "newUI_btn2.png", chargeCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2}) 
               
            local function beginCallback()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                if vo.fnunlimit <= 0 then                          
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zshp_rebegin_tips1"),28)
                elseif vo.cnumlimit <= 0 then    
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zshp_rebegin_tips2"),28)
                else
                    local function rechargeSureCallBack()
                        local function rebegincmdCallBack(fn, data)
                            local ret, sData = base:checkServerData(data)
                            if ret == true and sData.data.zshp then
                                acZshpVoApi:updateData(sData.data.zshp)
                                self:refreshCard()
                                self:reAddEff()
                                self:addbottom()
                            end
                        end
                        socketHelper:zshp_rebegin(rebegincmdCallBack)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rechargeSureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_zshp_rebegin_tips3"),nil,self.layerNum+1)
                end
            end
            local rebeginbtn =  G_addBtn(self.bottomBg, self.layerNum, ccp(550,50), getlocal("ac_zshp_rebegin"), "newUI_btn2.png", "newUI_btn2.png", beginCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})    
            G_addWrapLb(self.bottomBg, ccp(550, 105), getlocal("ac_zshp_tips_2", {vo.fnunlimit}), G_getLS(20, 16), 150, {anchorCcp=ccp(0.5,0.5), lbType = "center", childNum=0})

        else
            -- 领取 从新开始
            self:addFourNum()
            local function chargeCallback()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                local function recieveCallBack(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.zshp then
                        local numtb = self:getThreenum()
                        local total = numtb[1] * 100 + numtb[2] * 100 + numtb[3] *100
                        local rd = {u={{gems=math.ceil(vo.chargeGem * total / 100),index=1}}}
                        FormatItem2(rd, false ,true)
                        playerVoApi:setGems(playerVoApi:getGems() + math.ceil(vo.chargeGem * total / 100))
                        acZshpVoApi:updateData(sData.data.zshp)
                        self:refreshCard()
                        self:reAddEff()
                        self:addbottom()
                    end
                end
                socketHelper:zshp_getGems(recieveCallBack)
            end
            local selbtn = G_addBtn(self.bottomBg, self.layerNum, ccp(320,50), getlocal("ac_zshp_get"), "newUI_btn2.png", "newUI_btn2.png", chargeCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2}) 
            local numtb = self:getThreenum()
            local total = numtb[1] * 100 + numtb[2] * 100 + numtb[3] * 100
            G_addWrapLb(self.bottomBg, ccp(300, 120), getlocal("ac_zshp_canget"), G_getLS(20, 18), 300, {anchorCcp=ccp(1,0.5), lbType = "right", childNum=0})
            G_addSp(self.bottomBg, ccp(320, 120), "IconGold.png", {anchorCcp=ccp(0.5, 0.5),childNum=2})
            G_addWrapLb(self.bottomBg, ccp(330, 120), getlocal(math.ceil(vo.chargeGem * total / 100)), G_getLS(20, 18), 150, {anchorCcp=ccp(0,0.5), fColor=ccc3(255, 232, 186), lbType = "left", childNum=0})
            local nestgems = self:getNextGems()
            if nestgems > 0 then
                G_addWrapLb(self.bottomBg, ccp(330, 215), getlocal("ac_zshp_getmore", {nestgems,(math.ceil(nestgems*total/ 100)) - (math.ceil(vo.chargeGem * total / 100))}), G_getLS(20, 18), 580, {anchorCcp=ccp(0.5,0.5), lbType = "center", childNum=0})
            end    
            local function beginCallback()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                if vo.fnunlimit <= 0 then                          
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zshp_rebegin_tips1"),28)
                elseif vo.cnumlimit <= 0 then    
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zshp_rebegin_tips2"),28)
                else
                    local function rechargeSureCallBack()
                        local function rebegincmdCallBack(fn, data)
                            local ret, sData = base:checkServerData(data)
                            if ret == true and sData.data.zshp then
                                acZshpVoApi:updateData(sData.data.zshp)
                                self:refreshCard()
                                self:reAddEff()
                                self:addbottom()
                            end
                        end
                        socketHelper:zshp_rebegin(rebegincmdCallBack)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rechargeSureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_zshp_rebegin_tips4"),nil,self.layerNum+1)
                end
            end
            local rebeginbtn =  G_addBtn(self.bottomBg, self.layerNum, ccp(550,50), getlocal("ac_zshp_rebegin"), "newUI_btn2.png", "newUI_btn2.png", beginCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})    
            G_addWrapLb(self.bottomBg, ccp(550, 105), getlocal("ac_zshp_tips_2", {vo.fnunlimit}), G_getLS(20, 16), 150, {anchorCcp=ccp(0.5,0.5), lbType = "center", childNum=0})

        end
    elseif #vo.seq < 3 and vo.status == 1 then
        --三个百分位  重新开始
        self:addthreeNum()
        local function beginCallback()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            if vo.fnunlimit <= 0 then                          
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zshp_rebegin_tips1"),28)
            elseif vo.cnumlimit <= 0 then    
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zshp_rebegin_tips2"),28)
            else
                local function rebegincmdCallBack(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.zshp then
                        acZshpVoApi:updateData(sData.data.zshp)
                        self:refreshCard()
                        self:reAddEff()
                        self:addbottom()
                    end
                end
                socketHelper:zshp_rebegin(rebegincmdCallBack)
            end
        end
        local selbtn =  G_addBtn(self.bottomBg, self.layerNum, ccp(320,60), getlocal("ac_zshp_rebegin"), "newUI_btn2.png", "newUI_btn2.png", beginCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})
        G_addWrapLb(self.bottomBg, ccp(320,20), getlocal("ac_zshp_tips_2", {vo.fnunlimit}), G_getLS(20, 16), 150, {anchorCcp=ccp(0.5,0.5), lbType = "center", childNum=0})

    elseif #vo.seq <= 0 and vo.status == 0 then
        --三个百分位  免费翻牌
        self:addthreeNum()
        local function beginCallback()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            if vo.fnunlimit <= 0 then                          
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zshp_rebegin_tips1"),28)
            elseif vo.cnumlimit <= 0 then    
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_zshp_rebegin_tips2"),28)
            else
                local function begincmdCallBack(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.zshp then
                        acZshpVoApi:updateData(sData.data.zshp)
                        self:addbottom()
                        for i = 1, 5 do    
                            self.allEff[i]:setVisible(true)
                        end
                    end
                end
                socketHelper:zshp_begin(begincmdCallBack)
            end
        end

        local selbtn =  G_addBtn(self.bottomBg, self.layerNum, ccp(320,60), getlocal("ac_zshp_free"), "newUI_btn2.png", "newUI_btn2.png", beginCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})
        G_addWrapLb(self.bottomBg, ccp(320,105), getlocal("ac_zshp_tips_1"), G_getLS(20, 18), 500, {anchorCcp=ccp(0.5,0.5),fColor=ccc3(243, 209, 92), lbType = "center", childNum=0})
        G_addWrapLb(self.bottomBg, ccp(320, 20), getlocal("ac_zshp_tips_2", {vo.fnunlimit}), G_getLS(20, 16), 550, {anchorCcp=ccp(0.5,0.5), lbType = "center", childNum=0})
    end
end

function acZshpDialog:addFourNum()
    local vo = acZshpVoApi:getAcVo()
    local cfg = vo.acCfg
    G_addSp(self.bottomBg, ccp(20, 170), "IconGold.png", {anchorCcp=ccp(0.5, 0.5),childNum=2})
    local numbg0 = G_addSp(self.bottomBg, ccp(70 , 170), "ac_zshp_num_bg_2.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    G_addSp(self.bottomBg, ccp(110, 170), "ac_zshp_cheng.png", {anchorCcp=ccp(0.5, 0.5),childNum=2})
    G_addSp(self.bottomBg, ccp(130, 170), "ac_zshp_leftk.png", {anchorCcp=ccp(0.5, 0.5),childNum=2})
    local numbg1 = G_addSp(self.bottomBg, ccp(180 , 170), "ac_zshp_num_bg_2.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    local numbg2 = G_addSp(self.bottomBg, ccp(280 , 170), "ac_zshp_num_bg_2.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    local numbg3 = G_addSp(self.bottomBg, ccp(380 , 170), "ac_zshp_num_bg_2.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    G_addSp(self.bottomBg, ccp(230 , 170), "ac_zshp_jia.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    G_addSp(self.bottomBg, ccp(330 , 170), "ac_zshp_jia.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    G_addSp(self.bottomBg, ccp(450 , 170), "ac_zshp_deng.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    G_addSp(self.bottomBg, ccp(430, 170), "ac_zshp_rightk.png", {anchorCcp=ccp(0.5, 0.5),childNum=2})
    if #vo.seq >= 3 then
        G_addWrapLb(numbg0, ccp(numbg0:getContentSize().width/2, numbg0:getContentSize().height/2), vo.chargeGem, 20, 150, {fColor=ccc3(243, 209, 92), anchorCcp=ccp(0.5,0.5), lbType = "center", childNum=0})

        local numtb = self:getThreenum()
        G_addWrapLb(numbg1, ccp(numbg1:getContentSize().width/2, numbg1:getContentSize().height/2), (numtb[1]*100).."%", 20, 150, {fColor=ccc3(243, 209, 92), anchorCcp=ccp(0.5,0.5), lbType = "center", childNum=0})
        G_addWrapLb(numbg2, ccp(numbg2:getContentSize().width/2, numbg2:getContentSize().height/2), (numtb[2]*100).."%", 20, 150, {fColor=ccc3(243, 209, 92), anchorCcp=ccp(0.5,0.5), lbType = "center", childNum=0})
        G_addWrapLb(numbg3, ccp(numbg3:getContentSize().width/2, numbg3:getContentSize().height/2), (numtb[3]*100).."%", 20, 150, {fColor=ccc3(243, 209, 92), anchorCcp=ccp(0.5,0.5), lbType = "center", childNum=0})
        G_addWrapLb(self.bottomBg, ccp(500, 200), getlocal("ac_zshp_nowfanli"), G_getLS(20, 16), 150, {fColor=ccc3(243, 209, 92), anchorCcp=ccp(0,1), lbType = "left", childNum=0})
        local total = numtb[1] * 100  + numtb[2] * 100 + numtb[3]* 100
        --添加数字图片
        numpsr = self:setNumPicture(false, total, "ac_zshp_num_", 55,true)
        numpsr:setAnchorPoint(ccp(0.5,0.5))
        local nodeWidth = (string.len(total) + 2) *45 / 2
        numpsr:setPosition(ccp(480, 160))
        numpsr:setScale(0.5)
        self.bottomBg:addChild(numpsr,1)
    else
        G_addWrapLb(self.bottomBg, ccp(500, 200), getlocal("ac_zshp_topfanli"), G_getLS(20, 14), 150, {fColor=ccc3(243, 209, 92), anchorCcp=ccp(0,1), lbType = "left", childNum=0})
        local numstr = cfg.maxf * 100
        --添加数字图片
        numpsr = self:setNumPicture(false, numstr, "ac_zshp_num_", 55,true)
        numpsr:setAnchorPoint(ccp(0.5,0.5))
        local nodeWidth = (string.len(numstr) + 2) *45 / 2
        numpsr:setPosition(ccp(480, 160))
        numpsr:setScale(0.5)
        self.bottomBg:addChild(numpsr,1)
    end
end

function acZshpDialog:addthreeNum()
    local vo = acZshpVoApi:getAcVo()
    local cfg = vo.acCfg
    local numbg1 = G_addSp(self.bottomBg, ccp(100 , 170), "ac_zshp_num_bg.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    local numbg2 = G_addSp(self.bottomBg, ccp(250 , 170), "ac_zshp_num_bg.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    local numbg3 = G_addSp(self.bottomBg, ccp(400 , 170), "ac_zshp_num_bg.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    G_addSp(self.bottomBg, ccp(175 , 170), "ac_zshp_jia.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    G_addSp(self.bottomBg, ccp(325 , 170), "ac_zshp_jia.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    G_addSp(self.bottomBg, ccp(475 , 170), "ac_zshp_deng.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    if #vo.seq >= 3 then
        local numtb = self:getThreenum()
        G_addWrapLb(numbg1, ccp(numbg1:getContentSize().width/2, numbg1:getContentSize().height/2), (numtb[1]*100).."%", 24, 150, {fColor=ccc3(243, 209, 92), anchorCcp=ccp(0.5,0.5), lbType = "center", childNum=0})
        G_addWrapLb(numbg2, ccp(numbg2:getContentSize().width/2, numbg2:getContentSize().height/2), (numtb[2]*100).."%", 24, 150, {fColor=ccc3(243, 209, 92), anchorCcp=ccp(0.5,0.5), lbType = "center", childNum=0})
        G_addWrapLb(numbg3, ccp(numbg3:getContentSize().width/2, numbg3:getContentSize().height/2), (numtb[3]*100).."%", 24, 150, {fColor=ccc3(243, 209, 92), anchorCcp=ccp(0.5,0.5), lbType = "center", childNum=0})
        
        G_addWrapLb(self.bottomBg, ccp(500, 200), getlocal("ac_zshp_nowfanli"), G_getLS(20, 16), 150, {fColor=ccc3(243, 209, 92), anchorCcp=ccp(0,1), lbType = "left", childNum=0})
        local total = numtb[1] * 100  + numtb[2] * 100 + numtb[3]* 100
        --添加数字图片
        numpsr = self:setNumPicture(false, total, "ac_zshp_num_", 55, true)
        numpsr:setAnchorPoint(ccp(0.5,0.5))
        local nodeWidth = (string.len(total) + 2) *45 / 2
        numpsr:setPosition(ccp(480, 160))
        numpsr:setScale(0.5)
        self.bottomBg:addChild(numpsr,1)
    else
        G_addWrapLb(self.bottomBg, ccp(500, 200), getlocal("ac_zshp_topfanli"), G_getLS(20, 14), 150, {fColor=ccc3(243, 209, 92), anchorCcp=ccp(0,1), lbType = "left", childNum=0})
        local numstr = cfg.maxf * 100
        --添加数字图片
        numpsr = self:setNumPicture(false, numstr, "ac_zshp_num_", 55, true)
        numpsr:setAnchorPoint(ccp(0.5,0.5))
        local nodeWidth = (string.len(numstr) + 2) *45 / 2
        numpsr:setPosition(ccp(480, 160))
        numpsr:setScale(0.5)
        self.bottomBg:addChild(numpsr,1)
    end
end

function acZshpDialog:getThreenum()
    local vo = acZshpVoApi:getAcVo()
    local numtb = {0,0,0,0,0}
    numtb[1] = vo.curr[1][1]
    numtb[2] = vo.curr[2][1]
    numtb[3] = vo.curr[3][1]
    numtb[4] = vo.curr[4][1]
    numtb[5] = vo.curr[5][1]
    local function sortFun(a,b)
		return a > b
	end
	table.sort(numtb, sortFun)
     return numtb
end

function acZshpDialog:getThreenummax()
    local vo = acZshpVoApi:getAcVo()
    local numtb = self:getThreenum()
    local maxtb = {0,0,0}
    for j = 1 ,3 do
        for i = 1, 5 do
            if vo.curr[i][1] == numtb[j] then
                if j==1 or (j == 2 and maxtb[1] ~= i)  or (j ==3 and maxtb[1] ~= i and maxtb[2] ~= i) then
                    maxtb[j] = i
                end
            end
        end
    end
    return maxtb
end

function acZshpDialog:refreshCard()
    for k,v in pairs(self.allcards) do
        local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_zshp_card_close.png")
        if frame then
            self.allcards[k]:removeAllChildrenWithCleanup(true)
            self.allcards[k]:setDisplayFrame(frame)
        end
    end 
end

function acZshpDialog:getNextGems()
    local vo = acZshpVoApi:getAcVo()
    local  tmpStoreCfg=G_getPayCfg("platCfgStoreCfg")
    if tmpStoreCfg==nil then
        tmpStoreCfg=localCfg
    end
    local nextnum = 0
    local goldtb = tmpStoreCfg["gold"]
    for k,v in pairs(goldtb) do
        if  tonumber(goldtb[k]) == vo.chargeGem and k > 1 then
            nextnum = goldtb[k - 1]
        end
    end
    return tonumber(nextnum)
end

function acZshpDialog:setNumPicture(haveX, num, pictureName, picturelen, havePer)
    local numNode = CCNode:create()
    local len = string.len(tostring(num))
    local total = tonumber(num)
    if haveX == true then
        beginNum = CCSprite:createWithSpriteFrameName("ac_zshp_card_num_jia.png")
        numNode:addChild(beginNum)
        --beginNum:setScale(0.8)
        for i = 1,  len do
            local lastNum = math.floor(total / math.pow(10, len - i))
            total = total % math.pow(10, len - i)
            local numspr  = CCSprite:createWithSpriteFrameName(pictureName..lastNum..".png")
            numNode:addChild(numspr)
            numspr:setPositionX(picturelen * i)
        end
    else
        for i = 1, len do
            local lastNum = math.floor(total / math.pow(10, len - i))
            total = math.floor(total) % math.pow(10, len - i)
            local numspr  = CCSprite:createWithSpriteFrameName(pictureName..lastNum..".png")
            numNode:addChild(numspr)
            numspr:setPositionX(picturelen * i)
        end 
    end
    if havePer == true then
        endnum = CCSprite:createWithSpriteFrameName(pictureName.."bai"..".png")
        numNode:addChild(endnum)
        endnum:setPositionX(picturelen * (len + 1))
    end
    return numNode
end

function acZshpDialog:checkCardClickEnable()
    if math.abs(G_getCurDeviceMillTime() - self.setWaitTime) <= 2400 then
                return false
    else
                return true
    end
end

function acZshpDialog:reAddEff()
    local vo = acZshpVoApi:getAcVo()
    for i =1, 5 do
        -- if self.allEff[i] ~= nil then
        --     self.allEff[i]:removeFromParentAndCleanup(true)
        --     self.allEff[i] = nil
        -- end
        -- 添加特效 
        local effname = "ac_zshp_sel_"
        local effsp  = G_addOneEffRotation(self.allcards[i], ccp(self.allcards[i]:getContentSize().width/2, self.allcards[i]:getContentSize().height/2), 10, effname,{delay=0.1, scale = 2.0, isblend=false},nil, 1.2)
        self.allEff[i] = effsp
    end
    if  vo.status ~= 1 then
        for i = 1, 5 do    
            self.allEff[i]:setVisible(false)
        end
    end
end

function acZshpDialog:updateUI()
    local vo = acZshpVoApi:getAcVo()
    local cfg = vo.acCfg

end

function acZshpDialog:dispose()
    G_rp("public/acZshp/acZshp")
    G_rp("public/acZshp/acZshpEff")
    self.layerNum = nil
    self.bottomBg = nil
    if self.allcards then
        for k,v in pairs(self.allcards) do
            self.allcards[k] = nil
        end
        self.allcards = nil
    end

    if self.allEff then
        for k,v in pairs(self.allEff) do
            self.allEff[k] = nil
        end
        self.allEff = nil
    end
    self.setWaitTime = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
    
end