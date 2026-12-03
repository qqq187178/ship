acJjryGiftDialog=commonDialog:new()

function acJjryGiftDialog:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
    self.rewardCfg = {}
    self.selectIndex = 1   --页签
    self.giftIndex = 1     --礼包ID
    self.midAniLayer = {}
	return nc
end	

function acJjryGiftDialog:initBg()

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    self.vo= acJjryVoApi:getAcVo()
    
    local timeTips=GetTTFLabel(getlocal("activity_timeLabel") .. " :",G_getLS(20,16))
    timeTips:setColor(ccc3(101,227,254))
    timeTips:setAnchorPoint(ccp(0.5,0.5))
    timeTips:setPosition(ccp(G_SW / 2,G_SH - 90))
    self.bgLayer:addChild(timeTips,5)

    local timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et - 86400)
    local timeLabel=GetTTFLabel(timeStr,G_getLS(20,16))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))
    timeLabel:setPosition(ccp(G_SW / 2,G_getPy(timeTips) - 22))
    self.bgLayer:addChild(timeLabel,5)
    self.timeLabel = timeLabel

    local tb = {childNum = 5,anchorCcp = ccp(1, 0.5)}
    G_addInfoBtn(self.bgLayer, self.layerNum,ccp(G_SW - 18, G_SH-105), 3, "ac_jjry_gift_des",tb)
end

function acJjryGiftDialog:initTableView()
    self.vo = acJjryVoApi:getAcVo()
    local str = "public/acJjry/ac_jjry_bg2.jpg"
    local nfstr = "ac_jjry_yxlb_nf.png"
    local tvfstr = "ac_jjry_yxlb_lbxq.png"
    if self.vo and self.vo.appear and self.vo.appear >= 2 then
        str = "public/acJjry/ac_jjry_bg2_v" ..self.vo.appear .. ".jpg"
        nfstr = "ac_jjry_yxlb_nf_v" ..self.vo.appear .. ".png"
        tvfstr = "ac_jjry_yxlb_lbxq_v" ..self.vo.appear .. ".png"
    end 
    local xxBkg =CCSprite:create(str)
    xxBkg:setAnchorPoint(ccp(0,1))
    xxBkg:setPosition(0,G_SH - 80)
    self.bgLayer:addChild(xxBkg)
    self.bkg = xxBkg

    self.rewardLayer=CCLayer:create()
    self.rewardLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.rewardLayer:setPosition(G_SW / 2,141)
    self.bgLayer:addChild(self.rewardLayer,2)

    local function leftBtnCallback()
        self:chnagePage("left")
    end
    local function rightBtnCallback()
        self:chnagePage("right")
    end

    --切换按钮
    local leftBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(27,G_SH / 2), "", "ac_ftyx_yxlb_jt.png", "ac_ftyx_yxlb_jt.png", leftBtnCallback, {anchorCcp=ccp(0.5,0.5), tag=0, childNum=2})
    local rightBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW,G_SH / 2), "", "ac_ftyx_yxlb_jt.png", "ac_ftyx_yxlb_jt.png", rightBtnCallback, {anchorCcp=ccp(1,0.5), tag=0, childNum=2})
    self.leftBtn = leftBtn
    self.rightBtn = rightBtn
    self.leftBtn:setRotation(180)

    --页签红点
    local bW,bH = G_getW(rightBtn),G_getH(rightBtn)
    self.leftRedPoint = G_addSp(leftBtn,ccp(bW / 2,bH /2),"newNumBg.png",{anchorCcp=ccp(0.5,0.5)})
    self.rightRedPoint = G_addSp(rightBtn,ccp(bW / 2,bH /2),"newNumBg.png",{anchorCcp=ccp(0.5,0.5)})


    --礼包名字
    local nameFloor = G_addSp(self.bgLayer,ccp(G_SW / 2,G_SH - 622),nfstr,{anchorCcp = ccp(0.5,0.5)})
    self.giftName = G_addLb(nameFloor, ccp(G_getW(nameFloor) / 2,G_getH(nameFloor) / 2),"",G_getLS(22,18),{anchorCcp = ccp(0.5,0.5)})
    
    --礼包icon 
    local function giftIconFunc()
        -- body
    end
    -- local iconStr = "ac_ftyx_yxlb_icon" .. self.selectIndex .. ".png"
    -- self.giftIcon = G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW /2,G_SH - 450),"",iconStr,iconStr,giftIconFunc,{anchorCcp = ccp(0.5,0.5)})
    -- self.giftIcon:setDisabledImage(nil)
    -- self.giftIcon:setSelectedImage(nil)
    -- local giftEffect = G_addOneEff(self.giftIcon, ccp(G_getW(self.giftIcon) / 2,G_getH(self.giftIcon) / 2), 9, "ac_ftyx_eff_gift", {startIdx = 0,delay = 0.1, childNum=3, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    -- self:giftIconAni()




    local tvFloor = G_addSp(self.bgLayer,ccp(0,151),tvfstr,{anchorCcp = ccp(0,0)})
    local giftLb = G_addWrapLb(tvFloor,ccp(G_getW(tvFloor) / 2,G_getH(tvFloor) - 15),getlocal("ac_ftyx_gift_reward_title"),G_getLS(22,18),260,{anchorCcp=ccp(0.5, 0.5),lbType="center"})

    -- local function callBack(...)
    --     return self:eventHandler(...)
    -- end
    -- local hd= LuaEventHandler:createHandler(callBack)
    -- self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(565,85),nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    -- self.tv:setPosition(ccp(40,G_SH - 955))
    -- self.rewardLayer:addChild(self.tv)

    self:createBuyBtn()
    self:chnagePage()
    self:createMidIcon()
end

function acJjryGiftDialog:giftIconAni(node)
    local num = math.random(1, 10)
    local st = 5
    if num <= 5 then
        st = -5
    end
    local move1 = CCMoveBy:create(1,ccp(0,st))
    local move2 = CCMoveBy:create(1,ccp(0,-st))
    local acArr = CCArray:create()
    acArr:addObject(move1)
    acArr:addObject(move2)
    local seq = CCSequence:create(acArr)
    local repeatForever = CCRepeatForever:create(seq)
    node:runAction(repeatForever)
    local giftEffect = G_addOneEff(node, ccp(G_getW(node) / 2,G_getH(node) / 2), 9, "ac_ftyx_eff_gift", {startIdx = 0,delay = 0.1, childNum=3, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
end

function acJjryGiftDialog:refreshRewardList()
    if self.rewardLayer then
        self.rewardLayer:removeAllChildrenWithCleanup(true)
    end
    
    local itemW1 = 80
    local midW1 = 15
    local sx = 150
    local curConfig = self:getCurConfig()
    local tb = FormatItem(curConfig.r, nil, true)
    local num  = SizeOfTable(tb)
    local width = num * itemW1 + ((num - 1) * midW1)
    self.rewardLayer:setAnchorPoint(ccp(0.5,0.5))
    self.rewardLayer:setContentSize(CCSizeMake(width,itemW1))
    local posXTb = G_getIconSequencePosx(2,itemW1 + midW1,width/2,num)
    for k,v in pairs(tb) do
        local icon,iconScale
        icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5,0))
        icon:setPosition(ccp(posXTb[k] - width / 2,44))
        self.rewardLayer:addChild(icon)
        local numLb=GetTTFLabel("x"..FormatNumber(v.num),22/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)
        if v.type == "p" then
            G_showPropDetail2(v.key,icon,nil,nil,self.layerNum,88,0)
        end
    end
end


function acJjryGiftDialog:chnagePage(type)
    if type then
        self.selectIndex = type == "left" and self.selectIndex - 1 or self.selectIndex + 1
    end
    local max = SizeOfTable(self.vo.acCfg.giftList)
    self.selectIndex = self.selectIndex > max and max or self.selectIndex
    self.selectIndex = self.selectIndex < 1 and 1 or self.selectIndex
    self.leftBtn:setVisible(self.selectIndex > 1 and max > 1)
    self.rightBtn:setVisible(self.selectIndex < max and max > 1)

    self:updateView()
    self:refreshRedPoint()
    -- self.bkg:setVisible(self.selectIndex == 3 or  self.selectIndex == 4)
end

function acJjryGiftDialog:refreshRedPoint()
    self.leftRedPoint:setVisible(false)
    self.rightRedPoint:setVisible(false)
    local num = SizeOfTable(self.vo.acCfg.giftList)
    for i= 1,num do
        local nums = acJjryVoApi:getGiftInformation(i)
        if nums ~= nil and nums > 0 then 
            if i > self.selectIndex then
                self.rightRedPoint:setVisible(true)
            end
            if i < self.selectIndex then
                self.leftRedPoint:setVisible(true)
            end
        end
    end
end

function acJjryGiftDialog:createBuyBtn()
      -- 购买按钮
      local function touchBuy()
        local curConfig = self:getCurConfig()
        local state = acJjryVoApi:checkGiftState(curConfig)
        if curConfig.shouxin then
            return 
        end
        if state == 1 or state == 3 then        --免费或者领取
            local function ttcallFun(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.jjry.reward then
                    local nums = acJjryVoApi:getGiftInformation(self.selectIndex)
                    if nums == nil or nums == "" then 
                        acJjryVoApi:setGiftInformation(self.selectIndex, 0)
                    else
                        acJjryVoApi:setGiftInformation(self.selectIndex, nums - 1)
                    end
                    -- 奖励提示 --                    
                    local itemInfo = FormatItem(sData.data.jjry.reward)
                    G_dayin(itemInfo)
                    local showTb = {}
                    for k, v in pairs(itemInfo) do
                        if v.type == "jszlg" then
                            local acVo = activityVoApi:getActivityVo("jszlg")
                            if acVo and activityVoApi:isStart(acVo) == true then
                                if v.key == "p98" or v.key == "p99" then
                                else
                                    local keyLen = string.len(v.key)
                                    if keyLen >= 4 then
                                        acJszlgVoApi:showFormulaDialog(self.layerNum+1, v.key)
                                    else
                                        table.insert(showTb, v)
                                        G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                                    end
                                end
                            end
                        else
                            table.insert(showTb, v)
                            G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                        end
                    end
                    G_showRewardTip(showTb,true)
                    G_dadian2("ac_jjry_giftId_"..curConfig.gfId,1)
                    self:refreParentRedPoint()
                    self.vo:updateSpecialData(sData.data.jjry) 
                    self:updateView()
                end
            end
            socketHelper:jjry_zgreward(curConfig.gfId,ttcallFun)
        elseif state == 2 then
            local nums = acJjryVoApi:getGiftInformation(self.selectIndex)
            if nums == nil or nums == "" then 
                acJjryVoApi:setGiftInformation(self.selectIndex, 1)
            else
                acJjryVoApi:setGiftInformation(self.selectIndex, nums + 1)
            end
            if G_curPlatName()=="0" then 
                -- ------- 直购测试接口 --------
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData then
                        self:updateData()
                    end
                end
                local parStr=(zgmatchCfg.jjry  + curConfig.rechargeCN - 1).."_".. curConfig.gfId
                self:refreParentRedPoint()
                socketHelper:ftyx_testpay(parStr,realSwitchSubTab)
                ----- 直购测试接口 --------
            else
                local parStr=(zgmatchCfg.jjry  + curConfig.rechargeCN - 1).."_".. curConfig.gfId
                if G_isZhCN() == false then
                    parStr=(zgmatchCfg.jjry + curConfig.rechargeGER - 1).."_"..curConfig.gfId
                    self:refreParentRedPoint()
                    G_goZeroPay(curConfig.rechargeGER, parStr, self.layerNum)
                    self:updateData()
                else
                    self:refreParentRedPoint()
                    vipVoApi:gotoRecharge_forZeroPay(curConfig.rechargeCN, parStr)
                    self:updateData()
                end
            end
        end
    end

    local btnHeight = 40
    local curConfig = self:getCurConfig()
    local buybtn = G_addBtn(self.bgLayer, self.layerNum + 10, ccp(G_SW / 2, btnHeight), "", "ac_tjlb_btn_take.png", "ac_tjlb_btn_take_down.png", touchBuy, {anchorCcp=ccp(0.5,0), tag=0, childNum=2, touchNum = 100})
    local buybtnLabel = G_addWrapLb(buybtn, ccp(buybtn:getContentSize().width/ 2, buybtn:getContentSize().height/ 2), getlocal("aiTroops_lb16"), 20, buybtn:getContentSize().width, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    self.buybtn = buybtn
    self.buybtnLabel = buybtnLabel
    --vip点
    self.vipPic = G_addSp(buybtn, ccp(buybtn:getContentSize().width + 10, 0), "vipPoint.png",{scale=0.5})
    self.vipScore = G_addLb(self.vipPic, ccp(G_getW(self.vipPic) + 10 , 50 ), curConfig.vipPointGem, 40)
   
    --限购文本描述
    self.limitLb = G_addWrapLb(buybtn, ccp(G_getW(buybtn) / 2,G_getH(buybtn) + 20), "", G_getLS(20,16), 400, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
    self.resetLb = G_addWrapLb(buybtn, ccp(G_getW(buybtn) / 2,G_getH(buybtn) + 50), getlocal("ac_ftyx_gift_reset_tips"), G_getLS(20,16), 400, {anchorCcp=ccp(0.5, 0.5), lbType="center",fColor = ccc3(227,139,105)})
    
    -- self.buybtn:setDisabledImage(nil)
    self.buybtnLabel:setColor(ccc3(51, 34, 27))
end

function acJjryGiftDialog:refreParentRedPoint()
    eventDispatcher:dispatchEvent("jjry.redPoint")
end

function acJjryGiftDialog:getCurConfig()
    self.rewardCfg = G_clone(self.vo.acCfg.giftList[self.selectIndex])
    self.rewardCfg = acJjryVoApi:getGiftList(self.rewardCfg)
    self.rewardCfg = acJjryVoApi:sortGiftList(self.rewardCfg)
    return self.rewardCfg[self.giftIndex]
end

function acJjryGiftDialog:updateView()
    local curConfig = self:getCurConfig()
    local state = acJjryVoApi:checkGiftState(curConfig)
    self.buybtn:setEnabled(true)
    if state == 1  or state == 3 then         --1免费 2未购买 3可领取 
        local spNormal = CCSprite:createWithSpriteFrameName("ac_tjlb_btn_take.png")
        local spSelect = CCSprite:createWithSpriteFrameName("ac_tjlb_btn_take_down.png")
        self.buybtn:setNormalImage(spNormal)
        self.buybtn:setSelectedImage(spSelect)
        if state == 1 then
            self.buybtnLabel:setString(getlocal("daily_lotto_tip_2"))
        else
            self.buybtnLabel:setString(getlocal("aiTroops_lb16"))
        end
    elseif state == 2 or state == 4 then      
        local spNormal = CCSprite:createWithSpriteFrameName("ac_tjlb_btn_buy.png")
        local spSelect = CCSprite:createWithSpriteFrameName("ac_tjlb_btn_buydown.png")
        self.buybtn:setNormalImage(spNormal)
        self.buybtn:setSelectedImage(spSelect)
        local costStr = acJjryVoApi:getGiftRMB(curConfig)
        self.buybtnLabel:setString(costStr)
        if state == 4 then
            self.buybtn:setDisabledImage(spNormal)
            self.buybtn:setEnabled(false)
            self.buybtnLabel:setString(getlocal("hasBuy"))
        end
    end

    --加的vip分数
    if curConfig.rechargeCN > 0 then
        self.vipPic:setVisible(true)
        if G_isZhCN() == false then
            self.vipScore:setString(curConfig.vipPointGem)
        else
            self.vipScore:setString(curConfig.vipPointCN)
        end
    else
        self.vipPic:setVisible(false)
    end

    --限购
    if curConfig.limit ~= nil then
        self.limitLb = tolua.cast(self.limitLb,"CCLabelTTF")
        self.limitLb:setVisible(true)
        local giftD = acJjryVoApi:getGiftDataById(curConfig.gfId)
        if giftD and giftD[3] then
            self.limitLb:setString(getlocal("ac_ftlb_xg") .. curConfig.limit - giftD[3])
        else 
            self.limitLb:setString(getlocal("ac_ftlb_xg") .. curConfig.limit)
        end
    else
        self.limitLb = tolua.cast(self.limitLb,"CCLabelTTF")
        self.limitLb:setVisible(false)
    end

    --重置 ac_ftyx_gift_reset_tips
    if curConfig.isReset ~= 0 then
        self.resetLb = tolua.cast(self.resetLb,"CCLabelTTF")
        self.resetLb:setVisible(true)
    else
        self.resetLb = tolua.cast(self.resetLb,"CCLabelTTF")
        self.resetLb:setVisible(false)
    end

    --页签名字
    local nameArr = {getlocal("ac_jjry_gift_name2"),getlocal("ac_jjry_gift_name3"),getlocal("ac_jjry_gift_name1")}
    self.giftName:setString(nameArr[self.selectIndex] or '')

    
    self:refreshRewardList()

    -- local iconStr = "ac_ftyx_yxlb_icon" .. self.selectIndex .. ".png"
    -- local spNormal = CCSprite:createWithSpriteFrameName(iconStr)
    -- self.giftIcon:setNormalImage(spNormal)

    for k,v in pairs(self.midAniLayer) do
        v:setVisible(k == self.selectIndex)
        local x = k == self.selectIndex and 0  or 99999
        v:setPositionX(x)
    end
end 

function acJjryGiftDialog:eventHandler(handler,fn,idx,cel)
    local curConfig = self:getCurConfig()
    local tb = FormatItem(curConfig.r, nil, true)
    if fn=="numberOfCellsInTableView" then
        return #tb
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(95,85)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellData = tb[idx + 1]
    	if cellData then
            local sprite = G_getItemIcon(cellData,80,true,self.layerNum + 1,nil,nil,nil,nil,nil,true)
            sprite:setAnchorPoint(ccp(0,0))
            sprite:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(sprite)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    elseif fn=="ccScrollEnable" then
       
    end
end

function acJjryGiftDialog:updateData()
    eventDispatcher:dispatchEvent("jjry.close")
    self:close()
    -- local function jjryRefreshCallBack(fn,data)
    --     local ret,sData=base:checkServerData(data)
    --     if ret==true and sData.data.jjry then
    --         acJjryVoApi:updateData(sData.data.jjry)
    --         self:refreParentRedPoint()
    --         self:close()
    --     end
    -- end
    -- socketHelper:jjry_refresh(jjryRefreshCallBack)
end

function acJjryGiftDialog:createMidIcon()
    local MH = 1136 
    local midArr = {
        {
            {pos = ccp(343.5,G_SH-(MH - 855.5))},
            {pos = ccp(318.5,G_SH-(MH - 710.5))},
            {pos = ccp(176.5,G_SH-(MH - 758.5))},
            {pos = ccp(458.5,G_SH-(MH - 682.5))},
            {pos = ccp(258.5,G_SH-(MH - 588.5))},
        },
        {
            -- {pos = ccp(203,G_SH-(MH - 781.5))},
            -- {pos = ccp(332,G_SH-(MH - 774))},
            -- {pos = ccp(443.5,G_SH-(MH - 704))},
            -- {pos = ccp(281.5,G_SH-(MH - 641.5))},
            {pos = ccp(343.5,G_SH-(MH - 855.5))},
            {pos = ccp(318.5,G_SH-(MH - 710.5))},
            {pos = ccp(176.5,G_SH-(MH - 758.5))},
            {pos = ccp(458.5,G_SH-(MH - 682.5))},
            {pos = ccp(258.5,G_SH-(MH - 588.5))},
        },
        {
            {icon = "ac_jjry_gift1_1.png",pos = ccp(274,G_SH-(MH - 788))},
            {icon = "ac_jjry_gift1_2.png",pos = ccp(433,G_SH-(MH - 747))},
            {icon = "ac_jjry_gift1_3.png",pos = ccp(203,G_SH-(MH - 660))},
            {icon = "ac_jjry_gift1_4.png",pos = ccp(365,G_SH-(MH - 611))},
        },
    }
    local cfg2 = {mecha={{mf21=1,index=1},{mf22=1,index=2},{mf23=1,index=3},{mf24=1,index=4},{mf25=1,index=5}}}
    local cfg3 = {mecha={{mp1=1,index=1},{mp2=1,index=2},{mp3=1,index=3},{mp4=1,index=4},{mp5=1,index=5}}}
    if self.vo and self.vo.appear and self.vo.appear >= 2 then
        if self.vo.appear == 2 then
            cfg2 = {mecha={{mf31=1,index=1},{mf32=1,index=2},{mf33=1,index=3},{mf34=1,index=4},{mf35=1,index=5}}}
        elseif self.vo.appear == 3 then
            cfg2 = {mecha={{mf41=1,index=1},{mf42=1,index=2},{mf43=1,index=3},{mf44=1,index=4},{mf45=1,index=5}}}
        elseif self.vo.appear == 4 then
            cfg2 = {mecha={{mf51=1,index=1},{mf52=1,index=2},{mf53=1,index=3},{mf54=1,index=4},{mf55=1,index=5}}}
        elseif self.vo.appear == 5 then
            cfg2 = {mecha={{mf61=1,index=1},{mf62=1,index=2},{mf63=1,index=3},{mf64=1,index=4},{mf65=1,index=5}}}
        end
    end 
    local rd2 = FormatItem(cfg2,nil,true)
    local rd3 = FormatItem(cfg3,nil,true)

    for k,v in pairs(midArr) do
        local layer = CCLayer:create()
        for _k,_v in pairs(v) do
            local icon 
            if k == 3 then
                icon  = G_addSp(layer,_v.pos,_v.icon,{anchorCcp=ccp(0.5,0.5)})
            elseif k == 1 then
                icon = G_addItem(layer,self.layerNum,_v.pos,120,rd2[_k],{isNoBg = true,isShowNum = false,anchorCcp = ccp(0.5,0.5),tag = _k})
            elseif k == 2 then
                icon = G_addItem(layer,self.layerNum,_v.pos,120,rd3[_k],{isNoBg = true,isShowNum = false,anchorCcp = ccp(0.5,0.5),tag = _k})
            end
            self:giftIconAni(icon)
        end
        self.bgLayer:addChild(layer,3)
        self.midAniLayer[k] = layer
        layer:setVisible(k == self.selectIndex)
        layer:setPositionX(k == self.selectIndex and 0  or 99999)
    end

end

function acJjryGiftDialog:tick()
    if acJjryVoApi:acIsStop()==true then
        G_showTipsDialog(getlocal("activity_over"))
        self:close()
        do return end
    end
end

function acJjryGiftDialog:dispose()
    local str = "public/acJjry/ac_jjry_bg2.jpg"
    if self.vo and self.vo.appear and self.vo.appear >= 2 then
        str = "public/acJjry/ac_jjry_bg2_v" ..self.vo.appear .. ".jpg"
    end 
    G_rj(str)
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
