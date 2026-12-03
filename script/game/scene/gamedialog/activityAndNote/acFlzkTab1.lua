-- 福利折扣
acFlzkTab1=commonDialog:new()

function acFlzkTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    self.allcards = {}
    return nc
end

function acFlzkTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acFlzkTab1:initTableView()
    self.requeststand = false -- 是否请求过的标记
    local vo = acFlzkVoApi:getAcVo()
    G_addSp_noPlist(self.bgLayer, "public/acFlzk/ac_flzk_bottom.jpg", ccp(G_SW/2,0), {anchorCcp=ccp(0.5,0), childNum=1})
    self.centerBg = G_addSp_noPlist(self.bgLayer, "public/acFlzk/ac_flzk_bg.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 340), {anchorCcp=ccp(0.5,1), childNum=2})
    self:addCard()

    local function showRewardFun()
        local cfg = vo.acCfg
        local titleTb={}
        local rdTb={}
        for k,v in pairs(cfg.rewardPoolTb) do
            table.insert(titleTb, getlocal("ac_flzk_poolname_"..v))
            table.insert(rdTb, cfg[v])
        end

        G_showReward_new(self.layerNum+1, CCSizeMake(600, 650), nil, nil, titleTb, rdTb,getlocal("ac_flzk_spyl_lb"),nil,nil,nil, nil, nil, nil,nil, nil, nil,"noName")
    end
    G_addSp(self.bgLayer, ccp(G_SW-35, G_SH-320), "newUI_box.png", {anchorCcp=ccp(1,0), layerNum=self.layerNum, callFun=showRewardFun})
end

function acFlzkTab1:addCard()
    local vo = acFlzkVoApi:getAcVo()
    local cfg = vo.acCfg
    self.centerBg:removeAllChildrenWithCleanup(true)
    local postab = {{112, 681}, {320, 681}, {528, 681}, {112, 477}, {528, 477}, {112, 273}, {528, 273}}
    for i = 1, 7 do
        local bgNamestr = "ac_flzk_pai.png"
        if vo.deadline > 0 and vo.deadline - base.serverTime > 0 then
            bgNamestr = "ac_flzk_item_bg.png"
        end
        local cardbg = G_addSp(self.centerBg, ccp(postab[i][1], postab[i][2]), bgNamestr, {anchorCcp=ccp(0.5, 0.5), childNum=1}) 
        self.allcards[i] = cardbg
        if vo.deadline > 0 and vo.deadline - base.serverTime > 0 then
            local nowPrice = math.floor(cfg[vo.pool.."pri"][vo.prop[i][1]] * cfg[vo.pool.."dic"][vo.prop[i][1]])
            --添加物品
            local rd = FormatItem(cfg[vo.pool], nil, true)
            local icon,iconScale
            local function checkTvScroll()
                    return false
            end
            icon,iconScale = G_getItemIcon(rd[vo.prop[i][1]],100,true,self.layerNum,function()end)
            icon:setTouchPriority(-(self.layerNum-1)*20-3)
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setPosition(ccp(cardbg:getContentSize().width/2,110))
            cardbg:addChild(icon)
            local numLb=GetTTFLabel("x"..FormatNumber(rd[vo.prop[i][1]].num),22/iconScale)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setTag(88)
            numLb:setPosition(icon:getContentSize().width-5,5)
            icon:addChild(numLb)
        
            if rd[vo.prop[i][1]].type == "p" then
                G_showPropDetail2(rd[vo.prop[i][1]].key,icon,nil,nil,self.layerNum,88,0)
            end 
            -- 添加按钮
            local function buyCallBack()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                local function sureCallBack()
                    local function getCallBack(fn, data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true and sData.data.flzk then
                            acFlzkVoApi:updateData(sData.data.flzk)
                            if sData.data.reward then
                                FormatItem2(sData.data.reward, true, true)
                            end
                            G_dadian2("ac_flzk_buy_"..rd[vo.prop[i][1]].type.."_"..rd[vo.prop[i][1]].key,1)
                            self:addCard()
                        end
                        playerVoApi:setGems(playerVoApi:getGems() - nowPrice)
                    end
                    socketHelper:flzk_buy(getCallBack, i)
                end
                local function rechargeSureCallBack()
                    --去充值界面
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    end
                    G_closeAllCommonDialog()
                    local laylerNum = 25
                    vipVoApi:showRechargeDialog(laylerNum)    
                end
                if playerVo.gems >= nowPrice then
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_hhjj_lb16",{nowPrice}),nil,self.layerNum+1)
                elseif playerVo.gems < nowPrice then
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rechargeSureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_xrqd_lab24",{nowPrice}),nil,self.layerNum+1)
                end
            end 
            local buybtn = G_addBtn(cardbg, self.layerNum, ccp(cardbg:getContentSize().width/2,0), "", "ac_flzk_item_btn_nor.png", "ac_flzk_item_btn_nor.png", buyCallBack, {anchorCcp=ccp(0.5, 0)})
            if vo.prop[i][2] > 0 then
                buybtn:setEnabled(false)
                G_addWrapLb(buybtn, ccp(buybtn:getContentSize().width/2, buybtn:getContentSize().height/2), getlocal("soldOut"), G_getLS(18, 14), 150, {anchorCcp=ccp(0.5,0.5), childNum=2, lbType="center"}) 
            else
                G_addSp(buybtn, ccp(buybtn:getContentSize().width/2, buybtn:getContentSize().height/2), "IconGold.png", {anchorCcp=ccp(1, 0.5), childNum=1}) 
                G_addWrapLb(buybtn, ccp(buybtn:getContentSize().width/2, buybtn:getContentSize().height/2), nowPrice, 18, 150, {anchorCcp=ccp(0,0.5), childNum=2, lbType="left"}) 
            end
            -- 添加折扣前价钱 
            G_addSp(buybtn, ccp(buybtn:getContentSize().width/2-10, buybtn:getContentSize().height + 15), "IconGold.png", {anchorCcp=ccp(1, 0.5), scale = 0.8,childNum=1}) 
            local priceLb1 = G_addWrapLb(buybtn, ccp(buybtn:getContentSize().width/2- 10, buybtn:getContentSize().height+ 15), cfg[vo.pool.."pri"][vo.prop[i][1]], 18, 0, {anchorCcp=ccp(0,0.5), childNum=2, lbType="left"}) 
           -- G_addSp(buybtn, ccp(buybtn:getContentSize().width/2, buybtn:getContentSize().height + 15), "ac_flzk_redline.png", {anchorCcp=ccp(0.5, 0.5),childNum=1}) 
            local line = CCSprite:createWithSpriteFrameName("redline.jpg")
            line:setScaleX((priceLb1:getContentSize().width + 50)/line:getContentSize().width)
            line:setScaleY(0.5)
            line:setAnchorPoint(ccp(0.5, 0.5))
            line:setPosition(ccp(buybtn:getContentSize().width/2, priceLb1:getPositionY()))
            buybtn:addChild(line,5)
            --添加折扣标记
            local disbgstr = "ac_flzk_discount_1.png"
            if cfg[vo.pool.."dic"][vo.prop[i][1]] <= 0.4 then
                disbgstr = "ac_flzk_discount_3.png"
            elseif cfg[vo.pool.."dic"][vo.prop[i][1]] > 0.4 and cfg[vo.pool.."dic"][vo.prop[i][1]] <= 0.7 then
                disbgstr = "ac_flzk_discount_2.png"
            end
            local disbg = G_addSp(cardbg, ccp(0, cardbg:getContentSize().height - 22), disbgstr, {anchorCcp=ccp(0, 0.5),childNum=1}) 
            local disPer = 1 - cfg[vo.pool.."dic"][vo.prop[i][1]]
            G_addLb(disbg, ccp(10, G_getH(disbg)/2), "-"..getlocal("ac_ghost_lb3", {disPer * 100}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
        end
    end
    local discountBgstr = "ac_flzk_dic_background.png"
    if vo.deadline > 0 and vo.deadline - base.serverTime > 0  then
        discountBgstr = "ac_flzk_dic_front.png"
    end
    local discountBg = G_addSp(self.centerBg, ccp(320, 430), discountBgstr, {anchorCcp=ccp(0.5, 0.5), childNum=1})    
    if vo.deadline > 0 and vo.deadline - base.serverTime > 0 then
        G_addWrapLb(discountBg, ccp(discountBg:getContentSize().width/2, discountBg:getContentSize().height/2), getlocal("ac_flzk_poolname_"..vo.pool), G_getLS(20, 18), 130, {anchorCcp=ccp(0.5,0.5),fColor=ccc3(254, 226, 96), childNum=2, lbType="center"})
    end
    local btnPic = "ac_flzk_begin_btn_huang.png"
    local btnlbstr = "ac_flzk_btn_test"
    if vo.freenum > 0 then
        btnPic = "ac_flzk_begin_btn_lv.png"
        btnlbstr = "ac_flzk_btn_free"
    end
    local function clickBack()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if vo.freenum > 0 or vo.flzk_p1 > 0 then 
            local function sureCallBack()
                local function rechargeCallback(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.flzk then
                        acFlzkVoApi:updateData(sData.data.flzk)
                        if vo.freenum <= 0 then
                            G_dadian2("ac_flzk_getdis",1)
                        end
                        self.requeststand = true
                        if vo.deadline > 0 and vo.deadline - base.serverTime > 0 then
                            local function callBack()
                                self:addUnNormalEff()
                            end
                            local delay=CCDelayTime:create(1.0)
                            local callFunc1=CCCallFuncN:create(callBack)
                            local acArr1=CCArray:create()
                            acArr1:addObject(delay)
                            acArr1:addObject(callFunc1)
                            local seq1=CCSequence:create(acArr1)
                            self.centerBg:runAction(seq1)
                            
                        else
                            local scaletto1 = CCScaleTo:create(0.2,0.1,1)
                            local scaleto2 =  CCScaleTo:create(0.2,1,1)
                            local acArr=CCArray:create()
                            acArr:addObject(scaletto1)
                            acArr:addObject(scaleto2)
                            local seq=CCSequence:create(acArr)
                            discountBg:runAction(seq)
                            local function centereff()
                                local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_flzk_dic_front.png")
                                if frame then
                                    discountBg:setDisplayFrame(frame)
                                end
                                G_addWrapLb(discountBg, ccp(discountBg:getContentSize().width/2, discountBg:getContentSize().height/2), getlocal("ac_flzk_poolname_"..vo.pool), G_getLS(20, 18), 130, {anchorCcp=ccp(0.5,0.5),fColor=ccc3(254, 226, 96), childNum=2, lbType="center"})
                                G_addOneEff(self.centerBg, ccp(320, 430), 11, "ac_flzk_center_", {anchorCcp = ccp(0.5,0.5), isOne = true, delay = 0.065, scale = 2, childNum=3,isblend=false}) 
                            end
                            local delay=CCDelayTime:create(0.2)
                            local callFunc1=CCCallFuncN:create(centereff)
                            local acArr1=CCArray:create()
                            acArr1:addObject(delay)
                            acArr1:addObject(callFunc1)
                            local seq1=CCSequence:create(acArr1)
                            discountBg:runAction(seq1)
                            --7张小牌
                            for i = 1, 7 do
                                local delay1=CCDelayTime:create(0.6)
                                local scaletto3 = CCScaleTo:create(0.2,0.1,1)
                                local scaleto4 =  CCScaleTo:create(0.2,1,1)
                                local acArr2=CCArray:create()
                                acArr2:addObject(delay1)
                                acArr2:addObject(scaletto3)
                                acArr2:addObject(scaleto4)
                                local seq2 = CCSequence:create(acArr2)
                                self.allcards[i]:runAction(seq2)
                            end
                            for i = 1, 7 do
                                local function centereff()
                                    local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_flzk_item_bg.png")
                                    if frame then
                                        self.allcards[i]:setDisplayFrame(frame)
                                    end
                                    local nowPrice = math.floor(cfg[vo.pool.."pri"][vo.prop[i][1]] * cfg[vo.pool.."dic"][vo.prop[i][1]])
                                    --添加物品
                                    local rd = FormatItem(cfg[vo.pool], nil, true)
                                    local icon,iconScale
                                    local function checkTvScroll()
                                            return false
                                    end
                                    icon,iconScale = G_getItemIcon(rd[vo.prop[i][1]],100,true,self.layerNum,checkTvScroll)
                                    icon:setTouchPriority(-(self.layerNum-1)*20-2)
                                    icon:setAnchorPoint(ccp(0.5,0.5))
                                    icon:setPosition(ccp(self.allcards[i]:getContentSize().width/2,110))
                                    self.allcards[i]:addChild(icon)
                                    local numLb=GetTTFLabel("x"..FormatNumber(rd[vo.prop[i][1]].num),22/iconScale)
                                    numLb:setAnchorPoint(ccp(1,0))
                                    numLb:setTag(88)
                                    numLb:setPosition(icon:getContentSize().width-5,5)
                                    icon:addChild(numLb)
                            
                                    if rd[vo.prop[i][1]].type == "p" then
                                        G_showPropDetail2(rd[vo.prop[i][1]].key,icon,nil,nil,self.layerNum,88,0)
                                    end 
                                    -- 添加按钮
                                    local function buyCallBack()
                                        if G_checkClickEnable()==false then
                                            do
                                                return
                                            end
                                        else
                                            base.setWaitTime=G_getCurDeviceMillTime()
                                        end
                                        local function sureCallBack()
                                            local function getCallBack(fn, data)
                                                local ret, sData = base:checkServerData(data)
                                                if ret == true and sData.data.flzk then
                                                    acFlzkVoApi:updateData(sData.data.flzk)
                                                    self:addCard()
                                                end
                                                playerVoApi:setGems(playerVoApi:getGems() - nowPrice)
                                            end
                                            socketHelper:flzk_buy(getCallBack, i)
                                        end
                                        local function rechargeSureCallBack()
                                            --去充值界面
                                            if G_checkClickEnable()==false then
                                                do
                                                    return
                                                end
                                            end
                                            G_closeAllCommonDialog()
                                            local laylerNum = 25
                                            vipVoApi:showRechargeDialog(laylerNum)    
                                        end
                                        if playerVo.gems >= nowPrice then
                                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_hhjj_lb16",{nowPrice}),nil,self.layerNum+1)
                                        elseif playerVo.gems < nowPrice then
                                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rechargeSureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_xrqd_lab24",{nowPrice}),nil,self.layerNum+1)
                                        end
                                    end 
                                    local buybtn = G_addBtn(self.allcards[i], self.layerNum, ccp(self.allcards[i]:getContentSize().width/2,0), "", "ac_flzk_item_btn_nor.png", "ac_flzk_item_btn_nor.png", buyCallBack, {anchorCcp=ccp(0.5, 0)})
                                    if vo.prop[i][2] > 0 then
                                        buybtn:setEnabled(false)
                                        G_addWrapLb(buybtn, ccp(buybtn:getContentSize().width/2, buybtn:getContentSize().height/2), getlocal("soldOut"), G_getLS(18, 14), 150, {anchorCcp=ccp(0.5,0.5), childNum=2, lbType="center"}) 
                                    else
                                        G_addSp(buybtn, ccp(buybtn:getContentSize().width/2, buybtn:getContentSize().height/2), "IconGold.png", {anchorCcp=ccp(1, 0.5), childNum=1}) 
                                        G_addWrapLb(buybtn, ccp(buybtn:getContentSize().width/2, buybtn:getContentSize().height/2), nowPrice, 18, 150, {anchorCcp=ccp(0,0.5), childNum=2, lbType="left"}) 
                                    end
                                    -- 添加折扣前价钱 
                                    G_addSp(buybtn, ccp(buybtn:getContentSize().width/2-10, buybtn:getContentSize().height + 15), "IconGold.png", {anchorCcp=ccp(1, 0.5), scale = 0.8,childNum=1}) 
                                    G_addWrapLb(buybtn, ccp(buybtn:getContentSize().width/2- 10, buybtn:getContentSize().height+ 15), cfg[vo.pool.."pri"][vo.prop[i][1]], 18, 150, {anchorCcp=ccp(0,0.5), childNum=2, lbType="left"}) 
                                    G_addSp(buybtn, ccp(buybtn:getContentSize().width/2, buybtn:getContentSize().height + 15), "ac_flzk_redline.png", {anchorCcp=ccp(0.5, 0.5),childNum=1}) 
                        
                                    --添加折扣标记
                                    local disbgstr = "ac_flzk_discount_1.png"
                                    if cfg[vo.pool.."dic"][vo.prop[i][1]] <= 0.4 then
                                        disbgstr = "ac_flzk_discount_3.png"
                                    elseif cfg[vo.pool.."dic"][vo.prop[i][1]] > 0.4 and cfg[vo.pool.."dic"][vo.prop[i][1]] <= 0.7 then
                                        disbgstr = "ac_flzk_discount_2.png"
                                    end
                                    local disbg = G_addSp(self.allcards[i], ccp(0, self.allcards[i]:getContentSize().height - 25), disbgstr, {anchorCcp=ccp(0, 0.5),childNum=1}) 
                                    local disPer = 1 - cfg[vo.pool.."dic"][vo.prop[i][1]]
                                    G_addLb(disbg, ccp(10, G_getH(disbg)/2), "-"..getlocal("ac_ghost_lb3", {disPer * 100}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
                                    G_addOneEff(self.allcards[i], ccp(self.allcards[i]:getContentSize().width/2, self.allcards[i]:getContentSize().height/2), 9, "ac_flzk_card_", {anchorCcp = ccp(0.5,0.5), isOne = true, delay = 0.1, scale = 2, childNum=3,isblend=false}) 
                                end
                                local delay=CCDelayTime:create(0.8)
                                local callFunc1=CCCallFuncN:create(centereff)
                                local acArr1=CCArray:create()
                                acArr1:addObject(delay)
                                acArr1:addObject(callFunc1)
                                local seq1=CCSequence:create(acArr1)
                                self.allcards[i]:runAction(seq1)
                            end

                            local function callBack()
                                self:addCard()
                            end
                            local delay=CCDelayTime:create(1.8)
                            local callFunc1=CCCallFuncN:create(callBack)
                            local acArr1=CCArray:create()
                            acArr1:addObject(delay)
                            acArr1:addObject(callFunc1)
                            local seq1=CCSequence:create(acArr1)
                            self.centerBg:runAction(seq1)
                        end
                    end
                end
                socketHelper:flzk_getDis(rechargeCallback)
            end
            if vo.freenum > 0 then
                sureCallBack()
            else
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_flzk_tips"),nil,self.layerNum+1)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_flzk_no_chance"),28)
        end
    end
    local btn = G_addBtn(self.centerBg, self.layerNum, ccp(320,253), getlocal(btnlbstr), btnPic, btnPic, clickBack, {anchorCcp=ccp(0.5,0.5)})
    --添加按钮上下文本 
    if vo.freenum <= 0 then
        local rd = FormatItem({flzk={{p1=1,index=1}}}, true ,true)[1]
        local sp1 = G_addItem(self.centerBg, self.layerNum, ccp(270, 190), 50, rd, {childNum = 3,isNoBg=true})
        local lb1 = G_addWrapLb(self.centerBg, ccp(sp1:getPositionX()+sp1:getContentSize().width/ 2 + 10,sp1:getPositionY()), "1/"..vo.flzk_p1, 20, 0, {anchorCcp=ccp(0,0.5), childNum=2, lbType="left"}) 
        if vo.flzk_p1 <= 0 and vo.freenum <= 0 then
            lb1:setColor(ccc3(249, 78, 65))
        end
    end
    -- 添加倒计时部分
    if vo.deadline > 0 and vo.deadline - base.serverTime > 0 then
        self.requeststand = true
        G_addWrapLb(self.centerBg, ccp(320, 330), getlocal("ac_flzk_buy_end"), G_getLS(22, 18), 0, {anchorCcp=ccp(0.5,0.5), childNum=2, lbType="center"}) 
        local timestr = vo.deadline - base.serverTime
        if  timestr < 0 then
            timestr = 0
        end
        self.timelb = G_addWrapLb(self.centerBg, ccp(320, 300), getlocal(GetTimeStrForFleetSlot(timestr)), 20, 0, {anchorCcp=ccp(0.5,0.5), childNum=2,fColor=ccc3(255, 59, 60), lbType="center"}) 
    end
end
--添加不正常翻牌的特效
function acFlzkTab1:addUnNormalEff()
    local vo = acFlzkVoApi:getAcVo()
    local cfg = vo.acCfg
    self.centerBg:removeAllChildrenWithCleanup(true)
    local postab = {{112, 681}, {320, 681}, {528, 681}, {112, 477}, {528, 477}, {112, 273}, {528, 273}}
    for i = 1, 7 do
        local  bgNamestr = "ac_flzk_pai.png"
        local cardbg = G_addSp(self.centerBg, ccp(postab[i][1], postab[i][2]), bgNamestr, {anchorCcp=ccp(0.5, 0.5), childNum=1}) 
        self.allcards[i] = cardbg
    end
    local discountBgstr = "ac_flzk_dic_background.png"
    local discountBg = G_addSp(self.centerBg, ccp(320, 430), discountBgstr, {anchorCcp=ccp(0.5, 0.5), childNum=1})    
    local btnPic = "ac_flzk_begin_btn_huang.png"
    local btnlbstr = "ac_flzk_btn_test"
    if vo.freenum > 0 then
        btnPic = "ac_flzk_begin_btn_lv.png"
        btnlbstr = "ac_flzk_btn_free"
    end
    local btn = G_addBtn(self.centerBg, self.layerNum, ccp(320,253), getlocal(btnlbstr), btnPic, btnPic, function()end, {anchorCcp=ccp(0.5,0.5)})
    local scaletto1 = CCScaleTo:create(0.2,0.1,1)
    local scaleto2 =  CCScaleTo:create(0.2,1,1)
    local acArr=CCArray:create()
    acArr:addObject(scaletto1)
    acArr:addObject(scaleto2)
    local seq=CCSequence:create(acArr)
    discountBg:runAction(seq)
    local function centereff()
        local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_flzk_dic_front.png")
        if frame then
            discountBg:setDisplayFrame(frame)
        end
        G_addWrapLb(discountBg, ccp(discountBg:getContentSize().width/2, discountBg:getContentSize().height/2), getlocal("ac_flzk_poolname_"..vo.pool), G_getLS(20, 18), 130, {anchorCcp=ccp(0.5,0.5),fColor=ccc3(254, 226, 96), childNum=2, lbType="center"})
        G_addOneEff(self.centerBg, ccp(320, 430), 11, "ac_flzk_center_", {anchorCcp = ccp(0.5,0.5), isOne = true, delay = 0.065, scale = 2, childNum=3,isblend=false}) 
    end
    local delay=CCDelayTime:create(0.2)
    local callFunc1=CCCallFuncN:create(centereff)
    local acArr1=CCArray:create()
    acArr1:addObject(delay)
    acArr1:addObject(callFunc1)
    local seq1=CCSequence:create(acArr1)
    discountBg:runAction(seq1)
    --7张小牌
    for i = 1, 7 do
        local delay1=CCDelayTime:create(0.6)
        local scaletto3 = CCScaleTo:create(0.2,0.1,1)
        local scaleto4 =  CCScaleTo:create(0.2,1,1)
        local acArr2=CCArray:create()
        acArr2:addObject(delay1)
        acArr2:addObject(scaletto3)
        acArr2:addObject(scaleto4)
        local seq2 = CCSequence:create(acArr2)
        self.allcards[i]:runAction(seq2)
    end
    for i = 1, 7 do
        local function centereff()
            local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_flzk_item_bg.png")
            if frame then
                self.allcards[i]:setDisplayFrame(frame)
            end
            local nowPrice = math.floor(cfg[vo.pool.."pri"][vo.prop[i][1]] * cfg[vo.pool.."dic"][vo.prop[i][1]])
            --添加物品
            local rd = FormatItem(cfg[vo.pool], nil, true)
            local icon,iconScale
            local function checkTvScroll()
                    return false
            end
            icon,iconScale = G_getItemIcon(rd[vo.prop[i][1]],100,true,self.layerNum,checkTvScroll)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setAnchorPoint(ccp(0.5,0.5))
            icon:setPosition(ccp(self.allcards[i]:getContentSize().width/2,110))
            self.allcards[i]:addChild(icon)
            local numLb=GetTTFLabel("x"..FormatNumber(rd[vo.prop[i][1]].num),22/iconScale)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setTag(88)
            numLb:setPosition(icon:getContentSize().width-5,5)
            icon:addChild(numLb)
    
            if rd[vo.prop[i][1]].type == "p" then
                G_showPropDetail2(rd[vo.prop[i][1]].key,icon,nil,nil,self.layerNum,88,0)
            end 
            -- 添加按钮
            local function buyCallBack()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                local function sureCallBack()
                    local function getCallBack(fn, data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true and sData.data.flzk then
                            acFlzkVoApi:updateData(sData.data.flzk)
                            if sData.data.flzk.rewards then
                                FormatItem2(sData.data.flzk.rewards, true, true)
                            end
                            
                            self:addCard()
                        end
                        playerVoApi:setGems(playerVoApi:getGems() - nowPrice)
                    end
                    socketHelper:flzk_buy(getCallBack, i)
                end
                local function rechargeSureCallBack()
                    --去充值界面
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    end
                    G_closeAllCommonDialog()
                    local laylerNum = 25
                    vipVoApi:showRechargeDialog(laylerNum)    
                end
                if playerVo.gems >= nowPrice then
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_hhjj_lb16",{nowPrice}),nil,self.layerNum+1)
                elseif playerVo.gems < nowPrice then
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rechargeSureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_xrqd_lab24",{nowPrice}),nil,self.layerNum+1)
                end
            end 
            local buybtn = G_addBtn(self.allcards[i], self.layerNum, ccp(self.allcards[i]:getContentSize().width/2,0), "", "ac_flzk_item_btn_nor.png", "ac_flzk_item_btn_nor.png", buyCallBack, {anchorCcp=ccp(0.5, 0)})
            if vo.prop[i][2] > 0 then
                buybtn:setEnabled(false)
                G_addWrapLb(buybtn, ccp(buybtn:getContentSize().width/2, buybtn:getContentSize().height/2), getlocal("soldOut"), G_getLS(18, 14), 150, {anchorCcp=ccp(0.5,0.5), childNum=2, lbType="center"}) 
            else
                G_addSp(buybtn, ccp(buybtn:getContentSize().width/2, buybtn:getContentSize().height/2), "IconGold.png", {anchorCcp=ccp(1, 0.5), childNum=1}) 
                G_addWrapLb(buybtn, ccp(buybtn:getContentSize().width/2, buybtn:getContentSize().height/2), nowPrice, 18, 150, {anchorCcp=ccp(0,0.5), childNum=2, lbType="left"}) 
            end
            -- 添加折扣前价钱 
            G_addSp(buybtn, ccp(buybtn:getContentSize().width/2-10, buybtn:getContentSize().height + 15), "IconGold.png", {anchorCcp=ccp(1, 0.5), scale = 0.8,childNum=1}) 
            G_addWrapLb(buybtn, ccp(buybtn:getContentSize().width/2- 10, buybtn:getContentSize().height+ 15), cfg[vo.pool.."pri"][vo.prop[i][1]], 18, 150, {anchorCcp=ccp(0,0.5), childNum=2, lbType="left"}) 
            G_addSp(buybtn, ccp(buybtn:getContentSize().width/2, buybtn:getContentSize().height + 15), "ac_flzk_redline.png", {anchorCcp=ccp(0.5, 0.5),childNum=1}) 

            --添加折扣标记
            local disbgstr = "ac_flzk_discount_1.png"
            if cfg[vo.pool.."dic"][vo.prop[i][1]] <= 0.4 then
                disbgstr = "ac_flzk_discount_3.png"
            elseif cfg[vo.pool.."dic"][vo.prop[i][1]] > 0.4 and cfg[vo.pool.."dic"][vo.prop[i][1]] <= 0.7 then
                disbgstr = "ac_flzk_discount_2.png"
            end
            local disbg = G_addSp(self.allcards[i], ccp(0, self.allcards[i]:getContentSize().height - 22), disbgstr, {anchorCcp=ccp(0, 0.5),childNum=1}) 
            local disPer = 1 - cfg[vo.pool.."dic"][vo.prop[i][1]]
            G_addLb(disbg, ccp(10, G_getH(disbg)/2), "-"..getlocal("ac_ghost_lb3", {disPer * 100}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
            G_addOneEff(self.allcards[i], ccp(self.allcards[i]:getContentSize().width/2, self.allcards[i]:getContentSize().height/2), 9, "ac_flzk_card_", {anchorCcp = ccp(0.5,0.5), isOne = true, delay = 0.1, scale = 2, childNum=3,isblend=false}) 
        end
        local delay=CCDelayTime:create(0.8)
        local callFunc1=CCCallFuncN:create(centereff)
        local acArr1=CCArray:create()
        acArr1:addObject(delay)
        acArr1:addObject(callFunc1)
        local seq1=CCSequence:create(acArr1)
        self.allcards[i]:runAction(seq1)
    end

    local function callBack()
        self:addCard()
    end
    local delay=CCDelayTime:create(1.8)
    local callFunc1=CCCallFuncN:create(callBack)
    local acArr1=CCArray:create()
    acArr1:addObject(delay)
    acArr1:addObject(callFunc1)
    local seq1=CCSequence:create(acArr1)
    self.centerBg:runAction(seq1)
end

function acFlzkTab1:tick()
    local vo = acFlzkVoApi:getAcVo()
    local cfg = vo.acCfg
    local time = vo.deadline - base.serverTime
    if time < 0 then
        time = 0
        if self.requeststand == true then
            self:updateUI()
        end
    end
    if self.timelb and tolua.cast(self.timelb,"CCLabelTTF") then
        self.timelb:setString(getlocal(GetTimeStrForFleetSlot(time)))
    end 
end

function acFlzkTab1:updateUI()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.flzk then
            acFlzkVoApi:updateData(sData.data.flzk)
            self.requeststand = false 
            self:addCard()
        end
    end
    socketHelper:flzk_refresh(realSwitchSubTab)  
end

function acFlzkTab1:dispose()
    self.layerNum = nil
    self.timelb = nil
    self.requeststand = nil
    for k,v in pairs(self.allcards) do
        self.allcards[k] = nil
    end
    self.allcards = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

