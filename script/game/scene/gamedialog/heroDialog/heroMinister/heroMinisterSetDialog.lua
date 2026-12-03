heroMinisterSetDialog = smallDialog:new()
function heroMinisterSetDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 620
    nc.thisH = 900

    return nc
end

function heroMinisterSetDialog:init(layerNum, dataTb)
    
    self.layerNum = layerNum
    if dataTb then
        self.callBack=dataTb.callBack
        self.vo=dataTb.vo
        self.bid=dataTb.bid
        self.idx=dataTb.idx
    end
    self.selectVo=nil

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("heroMiniSter_lb45"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)
    
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,0))
    contentBg:setContentSize(CCSize(self.thisW - 4,self.thisH-50))
    contentBg:setPosition(ccp(self.thisW / 2, 0))
    self.bgLayer:addChild(contentBg)

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",closeFun,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1+1)*20-8)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    self.bgLayer:addChild(closeBtn)
    
    self:initTableView()

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

--设置对话框里的tableView
function heroMinisterSetDialog:initTableView()
    self.tvW=self.thisW
    self.tvH=self.thisH-60
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, self.tvLen)
end

function heroMinisterSetDialog:tvHandler(cell,idx,cellH)
    local sy=self:initInfo(cell)

    local voTb=heroMinisterVoApi:getHasMinisterVo()
    local cardH=180
    local y=math.ceil(#voTb/4)
    self.tvH2=y*cardH+16

    local function callFun(cell2,idx2,cellH2)
        self:tvHandler2(cell2,idx2,cellH2)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv2 = G_addTv(cell, ccp(0,80), self.layerNum+1, CCSizeMake(G_SW-20, sy-80), callFun, callFun2, self.tvH2, 1)

    local function nilFunc()
    end
    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
    bottomBg:setTouchPriority(-(self.layerNum-1+1)*20-4)
    local rect=CCSizeMake(640,G_SH-sy)
    bottomBg:setContentSize(rect)
    bottomBg:setOpacity(0)
    bottomBg:setAnchorPoint(ccp(0,0))
    bottomBg:setPosition(ccp(0,sy))
    self.bgLayer:addChild(bottomBg)
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),nilFunc)
    touchDialogBg:setTouchPriority(-(self.layerNum-1+1)*20-4)
    local rect=CCSizeMake(640,220)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setAnchorPoint(ccp(0,1))
    touchDialogBg:setOpacity(0)
    touchDialogBg:setPosition(ccp(0,80))
    self.bgLayer:addChild(touchDialogBg)

    local function setFun( ... )
        local function getDataback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                heroMinisterVoApi:updateData(sData)
                self:close()

                if self.callBack then
                    self.callBack()
                end
            end
        end
        if self.selectVo then
            socketHelper:minister_set(self.bid, self.selectVo.mid, self.idx, getDataback)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("heroMiniSter_lb52"),30)
        end
    end
    G_addBtn(cell, self.layerNum+1, ccp(self.tvW*0.5, 5), getlocal("heroMiniSter_lb45"), "minister_btn1.png", "minister_btn2.png", setFun, {touchNum=8, anchorCcp=ccp(0.5,0)})
end

function heroMinisterSetDialog:initInfo(cell)
    local xx=self.tvW*0.5-71
    if self.vo then
        xx=self.tvW-202
        local function showInfo()
            heroMinisterVoApi:showSXInfo(self.layerNum+1, self.vo)
        end
        heroMinisterVoApi:getCard(cell, ccp(60, self.tvH), self.vo, self.layerNum, showInfo)

        G_addSp(cell, ccp(self.tvW*0.5,self.tvH-80), "minister_arrow3.png", {anchorCcp=ccp(0.5,0.5)})
    end


    if self.selectVo then
        local function showInfo()
            heroMinisterVoApi:showSXInfo(self.layerNum+1, self.selectVo)
        end
        heroMinisterVoApi:getCard(cell, ccp(xx, self.tvH), self.selectVo, self.layerNum, showInfo)
    else
        local huiSp=G_addSp(cell, ccp(xx, self.tvH), "minister_bkg_hui.png", {anchorCcp=ccp(0,1)})
    end

    local sy=self.tvH-200
    G_addSp(cell, ccp(self.tvW*0.5, sy), "minister_titleBkg.png", {anchorCcp=ccp(0.5,0.5)})
    local tipsLb1=G_addWrapLb(cell, ccp(self.tvW*0.5, sy), getlocal("heroMiniSter_lb46"), G_getLS(22,18), self.tvW-10, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(244,135,57), lbType="center"})
    sy=sy-35

    local voTb=G_clone(heroMinisterVoApi:getBuildMinister(bid))
    if #voTb>0 then
        voTb=table.remove(voTb, self.idx)
    end

    local desc,id,num
    local desc2,id2,num2="",0,0
    local fColor=nil
    if self.vo==nil then
        desc,id,num=heroMinisterVoApi:getBuildDesc2(self.bid)
    else
        local voTb1={voTb[1], self.vo}
        desc,id,num=heroMinisterVoApi:getBuildDesc2(self.bid, voTb1)
    end
    if self.selectVo then
        local voTb2={voTb[1], self.selectVo}
        desc2,id2,num2=heroMinisterVoApi:getBuildDesc2(self.bid, voTb2)
    end
    if num>num2 then
        fColor=G_ColorRed
    elseif num<num2 then
        fColor=G_ColorEquipGreen
    end
    local descLb=G_addWrapLb(cell, ccp(10, sy), getlocal(desc, {num2}), G_getLS(20,16), self.tvW-20, {anchorCcp=ccp(0,0.5), lbType="center", fColor=fColor})
    sy=sy-G_getH(descLb)-6

    sy=sy-20
    G_addSp(cell, ccp(self.tvW*0.5, sy), "minister_titleBkg.png", {anchorCcp=ccp(0.5,0.5)})
    local tipsLb2=G_addWrapLb(cell, ccp(self.tvW*0.5, sy), getlocal("heroMiniSter_lb47"), G_getLS(22,18), self.tvW-10, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(244,135,57), lbType="center"})
    sy=sy-50
    self:addEffIcon(cell, sy)
    sy=sy-50
    return sy
end

function heroMinisterSetDialog:addEffIcon(cell, sy)
    local function clkTFFun(a,b,tag)
        heroMinisterVoApi:showTFInfo(self.layerNum+2, self.vo, tag)
    end
    local function clkTFFun2(a,b,tag)
        heroMinisterVoApi:showTFInfo(self.layerNum+2, self.selectVo, tag)
    end
    local function clkSkillFun1(a,b,tag)
        heroMinisterVoApi:showSkillInfoDialog(self.layerNum+2, self.vo.skillId, nil, self.vo.mid, true)
    end
    local function clkSkillFun2(a,b,tag)
        heroMinisterVoApi:showSkillInfoDialog(self.layerNum+2, self.selectVo.skillId, nil, self.selectVo.mid, true)
    end

    local midX=self.tvW*0.5-60
    if self.vo then
        local tfW=60
        for k,v in pairs(self.vo.tfIdTb) do
            local cfg=ministerCfg.buffEffectList[v]
            local tfIcon=cfg.icon
            midX=midX-(k-1)*(tfW+10)
            -- local iconbg="minister_skill_bkg"..cfg.attrType..".png"
            -- local iconBg=G_addSp(cell, ccp(midX,sy), iconbg, {anchorCcp=ccp(1,0.5)})
            -- iconBg:setScale(tfW/G_getW(iconBg))
            local sp=G_addSp(cell, ccp(midX,sy), tfIcon, {layerNum=self.layerNum+2, touchNum=5, callFun=clkTFFun, anchorCcp=ccp(1,0.5), tag=k})
            sp:setScale(tfW/G_getW(sp))

            if cfg.buildingIndex~=self.bid then
                local graySp=G_addSp(cell, ccp(midX,sy), "minister_skillMask2.png", {anchorCcp=ccp(1,0.5)})
                graySp:setScale(tfW/G_getW(graySp))
            end
        end
        if self.vo.skillId then
            local len=#self.vo.tfIdTb+1
            local cfg=ministerCfg.buffEffectList[self.vo.skillId]
            local tfIcon=cfg.icon
            midX=midX-(tfW+10)
            local iconbg="minister_skill_bkg"..cfg.attrType..".png"
            local iconBg=G_addSp(cell, ccp(midX,sy), iconbg, {anchorCcp=ccp(1,0.5)})
            iconBg:setScale(tfW/G_getW(iconBg))
            local sp=G_addSp(cell, ccp(midX,sy), tfIcon, {layerNum=self.layerNum+2, touchNum=5, callFun=clkSkillFun1, anchorCcp=ccp(1,0.5), tag=k})
            sp:setScale(tfW/G_getW(sp))
        end

        G_addSp(cell, ccp(self.tvW*0.5,sy), "minister_arrow2.png", {anchorCcp=ccp(0.5,0.5)})
        midX=self.tvW*0.5+60
    else
        midX=self.tvW*0.5-30
    end

    local addNum=self.selectVo and self.selectVo.skillId~=nil and 1 or 0
    if self.selectVo then
        local tfW=60
        if self.vo==nil then
            if #self.selectVo.tfIdTb+addNum==2 then
                midX=midX-35
            elseif #self.selectVo.tfIdTb+addNum==3 then
                midX=midX-70
            end
        end
        for k,v in pairs(self.selectVo.tfIdTb) do
            local cfg=ministerCfg.buffEffectList[v]
            local tfIcon=cfg.icon
            midX=midX+(k-1)*(tfW+10)
            -- local iconbg="minister_skill_bkg"..cfg.attrType..".png"
            -- local iconBg=G_addSp(cell, ccp(midX,sy), iconbg, {anchorCcp=ccp(0,0.5)})
            -- iconBg:setScale(tfW/G_getW(iconBg))
            local sp=G_addSp(cell, ccp(midX,sy), tfIcon, {layerNum=self.layerNum+2, touchNum=5, callFun=clkTFFun2, anchorCcp=ccp(0,0.5), tag=k})
            sp:setScale(tfW/G_getW(sp))

            if cfg.buildingIndex~=self.bid then
                local graySp=G_addSp(cell, ccp(midX,sy), "minister_skillMask2.png", {anchorCcp=ccp(0,0.5)})
                graySp:setScale(tfW/G_getW(graySp))
            end
        end
        if self.selectVo.skillId then
            local len=#self.selectVo.tfIdTb
            local cfg=ministerCfg.buffEffectList[self.selectVo.skillId]
            local tfIcon=cfg.icon
            midX=midX+(tfW+10)
            local iconbg="minister_skill_bkg"..cfg.attrType..".png"
            local iconBg=G_addSp(cell, ccp(midX,sy), iconbg, {anchorCcp=ccp(0,0.5)})
            iconBg:setScale(tfW/G_getW(iconBg))
            local sp=G_addSp(cell, ccp(midX,sy), tfIcon, {layerNum=self.layerNum+2, touchNum=5, callFun=clkSkillFun2, anchorCcp=ccp(0,0.5), tag=k})
            sp:setScale(tfW/G_getW(sp))
        end
    end

    
end

function heroMinisterSetDialog:tvHandler2(cell,idx,cellH)
    local function clkCardFun(a,b,tag)
        if self.tv2:getScrollEnable()==true and self.tv2:getIsScrolled()==false then
            local allVo=heroMinisterVoApi:getHasMinisterVo()
            if self.selectVo and self.selectVo.name==allVo[tag].name then
                do return end
            end

            self.selectVo=allVo[tag]
            self:updateUI()
        end
    end
    local voTb=heroMinisterVoApi:getHasMinisterVo(self.bid)
    local cardW=150
    local cardH=180
    for k,v in pairs(voTb) do
        local x=(k-1)%4
        local y=math.ceil(k/4)-1
        local cardSp,selectSp,tjSp=heroMinisterVoApi:getCard(cell, ccp(12+x*cardW, cellH-y*cardH-8), v, self.layerNum+1, clkCardFun, k, true)
        if self.selectVo and v.name==self.selectVo.name then
            selectSp:setVisible(true)
        end
        local isTj=heroMinisterVoApi:isTj(self.bid, v.mid)
        tjSp:setVisible(isTj)
    end
end

function heroMinisterSetDialog:updateUI()
    if self and self.tv and self.tv2 then
        local recordPoint=self.tv2:getRecordPoint()
        self.tv:reloadData()
        self.tv2:recoverToRecordPoint(recordPoint)
    end
end

function heroMinisterSetDialog:dispose()

    self.thisW = nil
    self.thisH = nil
    
end
