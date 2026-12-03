acEtjtbDrawDialog=newSmallDialog:new()

function acEtjtbDrawDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.dialogWidth = 540
    nc.dialogHeight = 760
    self.spLinghtArr= {}
    self.isClick = true
    self.curIndex = nil
    self.rewardData = nil
    self.rewardPosArr = {}                   --已经抽到的奖励
	return nc
end

function acEtjtbDrawDialog:initContent()
    self.vo = acEtjtbVoApi:getAcVo()
    self.tvData = acEtjtbVoApi:getNPData()
   
    local sbg = G_addSp_noPlist(self.bgLayer, "public/acEtjtb/ac_etjtb_draw_bg.png", ccp(0,0), {anchorCcp=ccp(0,0),scale = 1.23})
    local bH = 150
    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png", CCRect(9, 9, 2, 2),function()end)
    bkg:setAnchorPoint(ccp(0, 0))
    bkg:setPosition(ccp(8,self.dialogHeight - 220))
    bkg:setContentSize(CCSize(524, bH))
    self.bgLayer:addChild(bkg)

    local tips1 = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth / 2,218),getlocal("ac_etjtb_draw_tips1"),G_getLS(18,16),self.dialogWidth,{anchorCcp=ccp(0.5, 0.5), lbType="center"})
    local tips2 = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth / 2,80),getlocal("ac_etjtb_draw_tips2"),G_getLS(18,16),self.dialogWidth,{anchorCcp=ccp(0.5, 0.5), lbType="center"})

    local tFloor = G_addSp(bkg,ccp(0,bH),"newUI_bkg8.png",{anchorCcp = ccp(0,1)})

    local task_title = G_addWrapLb(tFloor, ccp(4, tFloor:getContentSize().height/2),getlocal("ladder_reward_list"),G_getLS(20,16),G_getW(tFloor),{anchorCcp=ccp(0, 0.5), lbType="left"})
    local size = SizeOfTable(self.tvData)
    self.closeBtn:setVisible(size <= 0)
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(488,90),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.tv:setPosition(ccp(50,self.dialogHeight - 212))
    self.bgLayer:addChild(self.tv)

    local function sureHandler()
        if not self.isClick then
            return 
        end
        self:unLockBox()
    end

    self.drawBtn = G_addBtn(sbg,self.layerNum,ccp(G_getW(sbg) / 2,G_getH(sbg) / 2),"","ac_etjtb_prop_xwb.png","ac_etjtb_prop_xwb.png",sureHandler,{anchorCcp = ccp(0.5,0.5)})
    self:createGrid()
    -- --宝箱消失
    -- local bxxs = G_addOneEff(self.bgLayer, ccp(200,200), 4, "xiaosan_0", {startIdx = 0,delay = 0.1, childNum=20, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    -- --选择特效
    -- local sz = G_addOneEff(self.bgLayer, ccp(200,300), 9, "xuankuang_0", {startIdx = 0,delay = 0.1, childNum=20, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    -- --拖尾
    -- local tw = G_addOneEff(self.bgLayer, ccp(200,400), 24, "tuowei_", {startIdx = 0,delay = 0.1, childNum=20, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    -- --宝箱出现
    -- local bxcx = G_addOneEff(self.bgLayer, ccp(200,500), 19, "baozha_", {startIdx = 0,delay = 0.1, childNum=20, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    -- --漩涡内吸
    -- local xwnx = G_addOneEff(self.bgLayer, ccp(200,600), 14, "neixi_", {startIdx = 0,delay = 0.1, childNum=20, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    self:showDrawBtnAni()
end

function acEtjtbDrawDialog:showDrawBtnAni(time)
    local time = time or 0.75
    self.drawBtn:stopAllActions()
    local rota1 = CCRotateBy:create(time,90)
    local carray2=CCArray:create()
    carray2:addObject(rota1)
    local seq = CCSequence:create(carray2)
    local repeatForever = CCRepeatForever:create(seq)
    self.drawBtn:runAction(repeatForever)
end

function acEtjtbDrawDialog:createGrid()
    local spacing = 5
    local gridWidth = 100
    local offsetY = 300
    local offsetX = 112.5
    local xArr = {0,1,2,3,3,3,3,2,1,0,0,0}  --偏移多少间距
    local yArr = {0,0,0,0,1,2,3,3,3,3,2,1}
    local rd = acEtjtbVoApi:getDrawRewardData()

    for key, value in pairs(rd) do
        local x = xArr[key] * (gridWidth + spacing) + offsetX
        local y = self.dialogHeight - yArr[key] * (gridWidth + spacing) - offsetY
        local icon,iconScale,iconbg = G_getItemIcon(value,gridWidth,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-20)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(ccp(x,y))
        self.bgLayer:addChild(icon,2)
        if value.type == "etjtb" then   --传送门特殊处理
            icon:setOpacity(0)
            local csm = G_addSp(self.bgLayer,ccp(x,y),value.pic,{anchorCcp = ccp(0.5,0.5),childNum=20})
            csm:setScale(0.75)
            local rota = CCRotateBy:create(0.5,20)
            local carray2=CCArray:create()
            carray2:addObject(rota)
            local seq = CCSequence:create(carray2)
            local repeatForever = CCRepeatForever:create(seq)
            csm:runAction(repeatForever)
        end

        local numLb=GetTTFLabel("x"..FormatNumber(value.num),22/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)

        local sp = G_addOneEff(self.bgLayer, ccp(x,y + 3), 9, "xuankuang_0", {startIdx = 0,delay = 0.1, childNum=20, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        -- local sp = G_addSp(iconbg,ccp(50,50),"ac_etjtb_pf.png",{anchorCcp = ccp(0.5,0.5),scale = 1.25})
        local mask = G_addScale9Sp(self.bgLayer,ccp(x,y), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(gridWidth, gridWidth), {anchorCcp=ccp(0.5,0.5), childNum=5,opacity = 200})
        sp:setVisible(false)
        local able = self:checkNp(key)
        if able then
            self.rewardPosArr[key] = key
        end
        mask:setVisible(self:checkShow(key))
        self.spLinghtArr[key] = {sp = sp,mask = mask,icon = icon}
    end
    --内吸效果
    self.neixi = G_addOneEff(self.drawBtn, ccp(G_getW(self.drawBtn) / 2,G_getH(self.drawBtn) / 2), 14, "neixi_", {startIdx = 0,delay = 0.1, childNum=19, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    self.neixi:setVisible(false)
end

function acEtjtbDrawDialog:checkShow(idx)
    local able = false
    for k1, v1 in pairs(self.rewardPosArr) do
        if idx == v1 then
            able = true
        end
    end
    return able
end

function acEtjtbDrawDialog:checkNp(idx)
    local able = false
    for k1, v1 in pairs(self.vo.np) do
        if idx == v1 then
            able = true
        end
    end
    return able
end

function acEtjtbDrawDialog:setMask()
    for key, value in pairs(self.spLinghtArr) do
        for k1, v1 in pairs(self.rewardPosArr) do
            if key == v1 then
                value.mask:setVisible(true)
            end
        end
    end
end

function acEtjtbDrawDialog:unLockBox()
    local function randBack(fn, data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then
            acEtjtbVoApi:updateData(sData.data.etjtb) 
            self.rewardData = sData.data.etjtb.reward
            self.rewardPos = acEtjtbVoApi:getRewardId()
            self:startDraw()
            self.tvData = acEtjtbVoApi:getNPData()

            self.closeBtn:setVisible(false)
        end
    end
    socketHelper:etjtb_rand(randBack)

    -- self.rewardPos = 5
    -- self:startDraw()
end

function acEtjtbDrawDialog:startDraw()
    self.neixi:setVisible(true)
    self:showDrawBtnAni(0.3)
    local index = self.curIndex or 0;
    local time = 0.5;
    -- self:setMask()
    self.isClick = false
    if index == 0 then
        self.spLinghtArr[1].sp:setVisible(true);
    else
        local shoIndex = index
        if shoIndex >= 12 then
            shoIndex = 11
        end
        local able = true
        while able do
            able = self:checkShow(shoIndex)
            if able then
                shoIndex = shoIndex + 1
                if shoIndex > 12 then
                    shoIndex = 1
                end
            end
        end
        self.spLinghtArr[shoIndex].sp:setVisible(true);
    end
    self:tempFunc(index,time,0);
end

function acEtjtbDrawDialog:tempFunc(index,time,curCount)
    local rewardNum = 12
    local delay = CCDelayTime:create(time);
    local callBack = CCCallFunc:create(function()
        self.spLinghtArr[index + 1].sp:setVisible(false);
        index = (index + 1) % rewardNum;
        self.spLinghtArr[index + 1].sp:setVisible(not (self:checkShow(index + 1)));

        if curCount < rewardNum + self.rewardPos - 3 then
            time = time - 0.2;
            if time <= 0.1 then
                time = 0.1;
                curCount = curCount + 1;
            end
        elseif curCount == rewardNum + self.rewardPos - 3 then
            time = time + 0.2;
            if time >= 0.5 then
                time = 0.5;
            end

            if time == 0.5 and (index + 1 == self.rewardPos) then
                self.curIndex = index + 1
                self:showDrawBtnAni(3)
                self.neixi:setVisible(false)
                self.rewardPosArr[self.rewardPos] = self.rewardPos
                self.spLinghtArr[self.rewardPos].sp:setVisible(false)
                local rd = acEtjtbVoApi:getDrawRewardData()
                if rd[self.rewardPos].type == "etjtb" then  --进入下一层
                    local function callback()
                        if self.dataTb.okCallBack then
                            self.dataTb.okCallBack()
                        end
                        self:close()
                    end
                    local delay=CCDelayTime:create(0.5)
                    local callFunc1=CCCallFuncN:create(callback)
                    local acArr1=CCArray:create()
                    acArr1:addObject(delay)
                    acArr1:addObject(callFunc1)
                    local seq1=CCSequence:create(acArr1)
                    self.bgLayer:runAction(seq1)
                else
                    local midicon,iconScale,iconbg = G_getItemIcon(rd[self.rewardPos],80,true,self.layerNum)
                    iconbg:setVisible(false)
                    local x,y = self.spLinghtArr[self.rewardPos].icon:getPosition()
                    midicon:setPosition(ccp(x,y))
                    self.bgLayer:addChild(midicon,10)
                    -- local icon = self.spLinghtArr[self.rewardPos].icon
                    local bxxs = G_addOneEff(midicon, ccp(G_getW(midicon) / 2,G_getH(midicon) / 2), 4, "xiaosan_0", {isOne = true,startIdx = 0,delay = 1 / 30, childNum=20, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                    local function callFunc()
                        midicon:setScale(1)
                        midicon:setPosition(ccp(self.dialogWidth / 2,310))
                        local function bxcxfunc()
                            local function moveCall()
                                -- 动作结束
                                if self.tv and tolua.cast(self.tv, "LuaCCTableView") then
                                    self.tv:reloadData()
                                end
                                if midicon then
                                    midicon:removeFromParentAndCleanup(true)
                                end
                                self.spLinghtArr[self.rewardPos].mask:setVisible(true)
                                if rd[self.rewardPos].type == "etjtb" then  --进入下一层
                                    local function callback()
                                        if self.dataTb.okCallBack then
                                            self.dataTb.okCallBack()
                                        end
                                        self:close()
                                    end
                                    local delay=CCDelayTime:create(0.5)
                                    local callFunc1=CCCallFuncN:create(callback)
                                    local acArr1=CCArray:create()
                                    acArr1:addObject(delay)
                                    acArr1:addObject(callFunc1)
                                    local seq1=CCSequence:create(acArr1)
                                    self.bgLayer:runAction(seq1)
                                else
                                    self.isClick = true
                                end
                            end
                            local tx,ty = self.tv:getPosition()
                            local move = CCMoveTo:create(0.3,ccp(tx + 30,ty + 40))
                            local delay = CCDelayTime:create(0.3)
                            local mcall = CCCallFunc:create(moveCall)
                            local carray2=CCArray:create()
                            carray2:addObject(move)
                            carray2:addObject(delay)
                            carray2:addObject(mcall)
                            local seq = CCSequence:create(carray2)
                            midicon:runAction(seq)
                            local tw = G_addOneEff(midicon, ccp(G_getW(midicon) / 2 + 5,G_getH(midicon) / 2 - 30), 24, "tuowei_", {isOne = true,rotation = -30,startIdx = 0,delay =0.2, childNum=20, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                        end
                        local bxcx = G_addOneEff(self.drawBtn, ccp(G_getW(self.drawBtn) / 2,G_getH(self.drawBtn) / 2), 19, "baozha_", {callBack = bxcxfunc,isOne = true,startIdx = 0,delay = 0.1, childNum=20, scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                    end
                    local scale = CCScaleTo:create(1 / 30 * 5,0)
                    local call = CCCallFunc:create(callFunc)
                    local carray2=CCArray:create()
                    carray2:addObject(scale)
                    carray2:addObject(call)
                    local seq = CCSequence:create(carray2)
                    midicon:runAction(seq)
                    self.bgLayer:stopAllActions();
                end
                return;
            end
        end
        self:tempFunc(index,time,curCount);
    end);
    local seq = CCSequence:createWithTwoActions(delay,callBack);
    self.bgLayer:runAction(seq);
end

function acEtjtbDrawDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.tvData
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(85,85)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellData = self.tvData[idx + 1]
    	if cellData then
            local sprite,iconScale = G_getItemIcon(cellData,80,true,self.layerNum + 1)
            sprite:setAnchorPoint(ccp(0,0))
            sprite:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(sprite)

            local numLb=GetTTFLabel("x"..FormatNumber(cellData.num),22/iconScale)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setTag(88)
            numLb:setPosition(sprite:getContentSize().width-5,5)
            sprite:addChild(numLb)
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    elseif fn=="ccScrollEnable" then
       
    end
end

function acEtjtbDrawDialog:dispose()
    self.rewardPosArr = {}
    self.curIndex = 0
    G_rj("public/acEtjtb/ac_etjtb_draw_bg.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end




