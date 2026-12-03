acJzzzRdDialog = smallDialog:new()

function acJzzzRdDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acJzzzRdDialog:init(layerNum,callback,idx)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.callback=callback
    self.idx=idx

    self.thisW=580
    self.thisH=680
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(self.thisW, self.thisH)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    local function nilFunc()
        self:close()
    end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("ac_jzzz_rd"..idx), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height - 40
    local visibleSizeWidth = self.bgLayer:getContentSize().width
    
    self.tvW=self.thisW
    self.tvH=self.thisH-50
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.thisW, self.tvH), callFun, callFun2, self.tvH, 1)
end

function acJzzzRdDialog:tvHandler(cell,idx,cellH)
    local vo=acJzzzVoApi:getAcVo()
    local cfg=vo.acCfg
    local rcfg=cfg["p"..self.idx]
    local bCfg=cfg.rewardPoolList[self.idx]

    self:addItemTb(rcfg[1].reward,cell, cellH)
    self:initBtn(cell, bCfg)
end

function acJzzzRdDialog:addItemTb(itemTb,cell,cellH)
    itemTb=FormatItem(itemTb,true,true)

    local sy=cellH-40
    local sp1 = G_addSp(cell, ccp(self.bgSize.width*0.5,sy), "ac_common_rd_title_bkg.png", {anchorCcp=ccp(0.5,0.5)})
    sp1:setScaleX(self.bgSize.width/sp1:getContentSize().width)

    local titleLb=GetTTFLabelWrap(getlocal("ac_jzzz_lb6"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0,0.5))
    -- titleLb:setColor(G_ColorYellowPro)
    titleLb:setPosition(10,sy)
    cell:addChild(titleLb,2)

    sy=sy-40
    local iconW = 80

    -- 检查tableview是否滑动
    local function checkTvScroll()
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            return true
        else
            return false
        end
    end
    for k,v in pairs(itemTb) do
        local sx=20+((k-1)%6)*(iconW+10)

        if v.type=="p" and v.id~=nil and (v.id>=446 and v.id<=450) then
            iconW = iconW + 10
        end

        local icon = G_getItemIcon(v,iconW,true,self.layerNum+1,checkTvScroll,self.tv)
        icon:setTouchPriority(-(self.layerNum-1)*20-3)
        cell:addChild(icon)
        icon:setAnchorPoint(ccp(0,1))
        icon:setPosition(sx, sy)

        local numStr=v.num
        local numLb = GetTTFLabel("x"..numStr,20)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(ccp(sx+iconW-2,sy-iconW+2))
        cell:addChild(numLb,1)

        if k%6==0 then
            sy=sy-(iconW+10)
        elseif k==SizeOfTable(itemTb) then
            sy=sy-(iconW+10)
        end
    end
    return sy
end

function acJzzzRdDialog:initBtn(cell, bCfg)
    local btnStr1=getlocal("ac_jzzz_lb7", {1})
    local btnStr2=getlocal("ac_jzzz_lb7", {10})
    if base.harmonyversion == 1 then
        btnStr1=getlocal("sh_ac_tzdh_designBtn",{1})
        btnStr2=getlocal("sh_ac_tzdh_designBtn",{10})
        local rewardData = G_getShenHeAward(acJzzzVoApi.name)
        local reward = FormatItem(rewardData)[1]
        
        local shenHeLb = GetTTFLabel(getlocal("sh_ac_jzzz_desc", {reward.name}), 18)
        shenHeLb:setAnchorPoint(ccp(0.5, 0.5))
        cell:addChild(shenHeLb)
        shenHeLb:setPosition(ccp(self.thisW*0.5, 120))
    end

    local vo=acJzzzVoApi:getAcVo()
    local freeNum=vo.lt
    local costOne=bCfg.cost
    local costTen=freeNum<10 and bCfg.mulCost or 0
    if acJzzzVoApi:isFree(self.idx)==true or freeNum>0 then
        costOne=0
    end

    local function buyFun(tag)
        if tag==10 and acJzzzVoApi:isFree(self.idx)==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_ainlt_lb11"),25)
            do return end
        end

        local costNum=tag==1 and costOne or costTen
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.jzzz then
                local oldNum=vo.s
                acJzzzVoApi:updateData(sData.data.jzzz)
                local jfNum=vo.s-oldNum

                if costNum>0 then
                    local diffGems = playerVoApi:getGems()-costNum
                    playerVoApi:setValue("gems",diffGems)

                    G_dadian2("acJzzz_btn_"..self.idx, tag)
                end

                local award = {}
                if base.harmonyversion == 1 and sData.data.jzzz.hReward then
                    local rd = FormatItem(sData.data.jzzz.hReward[1])[1]
                    table.insert(award, rd)
                    G_addPlayerAward(rd.type, rd.key, rd.id, rd.num, nil, true)
                end
                local rdTb=FormatItem(sData.data.jzzz.reward)
                for k, v in pairs(rdTb) do
                    local obj = v
                    table.insert(award, obj)
                    if obj.type == "h" then
                        heroVoApi:addSoul(obj.key, tonumber(obj.num))
                    else
                        G_addPlayerAward(obj.type, obj.key, obj.id, tonumber(obj.num), nil, true)
                    end
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_jzzz_lb18",{jfNum}),30)
                G_showRewardTip(award, true)
                self:updateUI()
            end
        end
        
        local function callFun()
            socketHelper:jzzz_lottery(self.idx, tag, realSwitchSubTab)
        end
        if costNum>0 then
            G_checkGem(costNum,getlocal("ac_ainlt_lb2",{costNum}),self.layerNum+1,callFun)
        else
            callFun()
        end
    end

    G_addWrapLb(cell, ccp(self.thisW*0.5, 150), getlocal("ac_jzzz_lb8",{freeNum}), G_getLS(20,16), self.thisW-60, {anchorCcp=ccp(0.5,0.5), lbType="center"})
    if costOne==0 then
        G_addLb(cell, ccp(self.thisW*0.25, 66), getlocal("daily_lotto_tip_2"), G_getLS(20,16), {anchorCcp=ccp(0.5,0)})
    else
        G_addSp(cell, ccp(self.thisW*0.25-10, 63), "IconGold.png", {anchorCcp=ccp(1,0)})
        G_addLb(cell, ccp(self.thisW*0.25-10, 66), costOne, G_getLS(20,16), {anchorCcp=ccp(0,0)})
    end
    G_addBtn(cell, self.layerNum+1, ccp(self.thisW*0.25, 10), btnStr1, "ac_common_btn1.png", "ac_common_btn2.png", buyFun, {anchorCcp=ccp(0.5,0), tag=1})

    if freeNum>=10 then
        G_addLb(cell, ccp(self.thisW*0.75, 66), getlocal("daily_lotto_tip_2"), G_getLS(20,16), {anchorCcp=ccp(0.5,0)})
    else
        G_addSp(cell, ccp(self.thisW*0.75-10, 63), "IconGold.png", {anchorCcp=ccp(1,0)})
        G_addLb(cell, ccp(self.thisW*0.75-10, 66), costTen, G_getLS(20,16), {anchorCcp=ccp(0,0)})
    end
    G_addBtn(cell, self.layerNum+1, ccp(self.thisW*0.75, 10), btnStr2, "ac_common_btn3.png", "ac_common_btn4.png", buyFun, {anchorCcp=ccp(0.5,0), tag=10})

    -- local function rewardFun()
    --     local str1=getlocal("ac_Jzzz_lb6")
    --     local str2=getlocal("ac_Jzzz_lb7")
    --     local rdTb1=cfg.rewardPool[1].reward
    --     local rdTb2=cfg.extraPool[1].reward
    --     G_showReward_new(self.layerNum+1, CCSizeMake(600, 600), nil, nil, {str1, str2}, {rdTb1, rdTb2}, getlocal("ac_jjhd_award"))
    -- end
    -- G_addBtn(cell, self.layerNum+1, ccp(G_SW-20, 166), "", "ac_Jzzz_btn1.png", "ac_Jzzz_btn1.png", rewardFun, {anchorCcp=ccp(1,0)})
end

function acJzzzRdDialog:updateUI()
    local vo = acJzzzVoApi:getAcVo()
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end


