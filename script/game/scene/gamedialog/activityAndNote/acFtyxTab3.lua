acFtyxTab3=commonDialog:new()

function acFtyxTab3:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
	return nc
end	

function acFtyxTab3:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    self.vo = acFtyxVoApi:getAcVo()
    self.rewardCfg = {}
    self.selectIndex = 1   --页签
    self.giftIndex = 1     --礼包ID
    self:initTableView()
    return self.bgLayer
end

function acFtyxTab3:initTableView()
    local xxBkg =CCSprite:create("public/acFtyx/ac_ftyx_yxlb_bg.jpg")
    xxBkg:setAnchorPoint(ccp(0,0))
    xxBkg:setPosition(0,0)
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
    local nameFloor = G_addSp(self.bgLayer,ccp(G_SW / 2,G_SH - 572),"ac_ftyx_yxlb_nf.png",{anchorCcp = ccp(0.5,0.5)})
    self.giftName = G_addLb(nameFloor, ccp(G_getW(nameFloor) / 2,G_getH(nameFloor) / 2),"",G_getLS(22,18),{anchorCcp = ccp(0.5,0.5)})
    
    --礼包icon 
    local function giftIconFunc()
        -- body
    end
    local iconStr = "ac_ftyx_yxlb_icon" .. self.selectIndex .. ".png"
    if self.selectIndex == 1 or self.selectIndex == 2 then
        local vo = acFtyxVoApi:getAcVo()
		if vo and vo.appear and vo.appear >= 2 then
            iconStr = "ac_ftyxV"..vo.appear.."_yxlb_icon" .. self.selectIndex .. ".png"
        end
    end
    self.giftIcon = G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW /2,G_SH - 450),"",iconStr,iconStr,giftIconFunc,{anchorCcp = ccp(0.5,0.5)})
    self.giftIcon:setDisabledImage(nil)
    self.giftIcon:setSelectedImage(nil)
    local giftEffect = G_addOneEff(self.giftIcon, ccp(G_getW(self.giftIcon) / 2,G_getH(self.giftIcon) / 2), 9, "ac_ftyx_eff_gift", {startIdx = 0,delay = 0.1, childNum=3, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    self:giftIconAni()


    local tvFloor = G_addSp(self.bgLayer,ccp(0,151),"ac_ftyx_yxlb_lbxq.png",{anchorCcp = ccp(0,0)})
    local giftLb = G_addWrapLb(tvFloor,ccp(G_getW(tvFloor) / 2,G_getH(tvFloor) - 15),getlocal("ac_ftyx_gift_reward_title"),G_getLS(22,18),260,{anchorCcp=ccp(0.5, 0.5),lbType="center"})

    -- local function callBack(...)
    --     return self:eventHandler(...)
    -- end
    -- local hd= LuaEventHandler:createHandler(callBack)
    -- self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(565,85),nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    -- self.tv:setPosition(ccp(40,G_SH - 955))
    -- self.rewardLayer:addChild(self.tv)

    -- 飞艇展示
    local vo = acFtyxVoApi:getAcVo()
    local shipIcon = G_showAirShip(self.vo.acCfg.showAirship,nil,false,false,nil)
    shipIcon:setScale(0.8)
    shipIcon:setPosition(ccp(G_SW /2,G_SH - 410))
    if vo and vo.appear and vo.appear == 2 then
        shipIcon:setPositionX(G_SW /2+20)
    end
    self.bgLayer:addChild(shipIcon)
    local giftEffect = G_addOneEff(shipIcon, ccp(G_getW(shipIcon) / 2,G_getH(shipIcon) / 2), 9, "ac_ftyx_eff_gift", {startIdx = 0,delay = 0.1, childNum=3, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    self:giftIconAni(shipIcon)

    self.shipIcon = shipIcon

    self:createBuyBtn()
    self:chnagePage()
end

function acFtyxTab3:giftIconAni(effSp)
    local move1 = CCMoveBy:create(1,ccp(0,5))
    local move2 = CCMoveBy:create(1,ccp(0,-5))
    local acArr = CCArray:create()
    acArr:addObject(move1)
    acArr:addObject(move2)
    local seq = CCSequence:create(acArr)
    local repeatForever = CCRepeatForever:create(seq)
    if effSp then
        effSp:runAction(repeatForever)
    else
        self.giftIcon:runAction(repeatForever)
    end
end

function acFtyxTab3:refreshRewardList()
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
        icon:setPosition(ccp(posXTb[k] - width / 2,41))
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


function acFtyxTab3:chnagePage(type)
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
    self.bkg:setVisible(self.selectIndex == 3 or  self.selectIndex == 4)
end

function acFtyxTab3:refreshRedPoint()
    self.leftRedPoint:setVisible(false)
    self.rightRedPoint:setVisible(false)
    local num = SizeOfTable(self.vo.acCfg.giftList)
    for i= 1,num do
        local hasR = acFtyxVoApi:checkHasGiftR(i)
        if hasR == true then 
            if i > self.selectIndex then
                self.rightRedPoint:setVisible(true)
            end
            if i < self.selectIndex then
                self.leftRedPoint:setVisible(true)
            end
        end
    end
end

function acFtyxTab3:createBuyBtn()
      -- 购买按钮
      local function touchBuy()
        local curConfig = self:getCurConfig()
        local state = acFtyxVoApi:checkGiftState(curConfig)
        if curConfig.shouxin then
            return 
        end
        if state == 1 or state == 3 then        --免费或者领取
            local function ttcallFun(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.ftyx.reward then
                    local nums = acFtyxVoApi:getGiftInformation(self.selectIndex)
                    if nums == nil or nums == "" then 
                        acFtyxVoApi:setGiftInformation(self.selectIndex, 0)
                    else
                        acFtyxVoApi:setGiftInformation(self.selectIndex, nums - 1)
                    end
                    -- 奖励提示 --                    
                    local itemInfo = FormatItem(sData.data.ftyx.reward)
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
                    G_dadian2("ac_ftyx_giftId_"..curConfig.gfId,1)
                    self.vo:updateSpecialData(sData.data.ftyx) 
                    self.parent:refreshRedPoint()

                    self:updateView()
                end
            end
            socketHelper:ftyx_zgreward(curConfig.gfId,ttcallFun)
        elseif state == 2 then
            local nums = acFtyxVoApi:getGiftInformation(self.selectIndex)
            if nums == nil or nums == "" then 
                acFtyxVoApi:setGiftInformation(self.selectIndex, 1)
            else
                acFtyxVoApi:setGiftInformation(self.selectIndex, nums + 1)
            end
            if G_curPlatName()=="0" then 
                -- ------- 直购测试接口 --------
                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData then
                        self.parent:close()
                    end
                end
                local parStr=(zgmatchCfg.ftyx  + curConfig.rechargeCN - 1).."_".. curConfig.gfId
                self.parent:refreshRedPoint()
                socketHelper:ftyx_testpay(parStr,realSwitchSubTab)
                ----- 直购测试接口 --------
            else
                local parStr=(zgmatchCfg.ftyx  + curConfig.rechargeCN - 1).."_".. curConfig.gfId
                if G_isZhCN() == false then
                    parStr=(zgmatchCfg.ftyx + curConfig.rechargeGER - 1).."_"..curConfig.gfId
                    self.parent:refreshRedPoint()
                    G_goZeroPay(curConfig.rechargeGER, parStr, self.layerNum)
                    self.parent:close()
                else
                    self.parent:refreshRedPoint()
                    vipVoApi:gotoRecharge_forZeroPay(curConfig.rechargeCN, parStr)
                    self.parent:close()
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
    
    self.buybtn:setDisabledImage(nil)
    self.buybtnLabel:setColor(ccc3(51, 34, 27))
end

function acFtyxTab3:getCurConfig()
    self.rewardCfg = G_clone(self.vo.acCfg.giftList[self.selectIndex])
    self.rewardCfg = acFtyxVoApi:getGiftList(self.rewardCfg)
    self.rewardCfg = acFtyxVoApi:sortGiftList(self.rewardCfg)
    return self.rewardCfg[self.giftIndex]
end

function acFtyxTab3:updateView()
    local curConfig = self:getCurConfig()
    local state = acFtyxVoApi:checkGiftState(curConfig)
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
    elseif state == 2 then      
        local spNormal = CCSprite:createWithSpriteFrameName("ac_tjlb_btn_buy.png")
        local spSelect = CCSprite:createWithSpriteFrameName("ac_tjlb_btn_buydown.png")
        self.buybtn:setNormalImage(spNormal)
        self.buybtn:setSelectedImage(spSelect)
        local costStr = acFtyxVoApi:getGiftRMB(curConfig)
        self.buybtnLabel:setString(costStr)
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
        local giftD = acFtyxVoApi:getGiftDataById(curConfig.gfId)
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
    local nameArr = {getlocal("ac_ftyx_gift_name1"),getlocal("ac_ftyx_gift_name2"),getlocal("ac_ftyx_gift_name3"),getlocal("ac_ftyx_gift_name4"),getlocal("ac_ftyx_gift_name5")}
    self.giftName:setString(nameArr[self.selectIndex] or '')

    --刷新奖励列表
    -- if self.tv then
    --     self.tv:reloadData()
    -- end
    self:refreshRewardList()

    -- 刷新展示的图标
    local iconStr = "ac_ftyx_yxlb_icon" .. self.selectIndex .. ".png"
    local vo = acFtyxVoApi:getAcVo()
    if vo and vo.appear and vo.appear >= 2 then
        iconStr = "ac_ftyxV"..vo.appear.."_yxlb_icon" .. self.selectIndex .. ".png"
    end
    local spNormal = CCSprite:createWithSpriteFrameName(iconStr)
    self.giftIcon:setNormalImage(spNormal)

    if self.selectIndex == 1 then -- 第一个page是飞艇
        self.shipIcon:setPositionX(G_SW/2)
        if vo and vo.appear == 2 then
            self.shipIcon:setPositionX(G_SW/2+20)
        end
        self.giftIcon:setVisible(false)
    else
        self.shipIcon:setPositionX(99999)
        self.giftIcon:setVisible(true)
    end
end

function acFtyxTab3:eventHandler(handler,fn,idx,cel)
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


function acFtyxTab3:dispose()
    G_rj("public/acFtyx/ac_ftyx_yxlb_bg.jpg")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
