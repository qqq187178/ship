heroMinisterRewardDialog = smallDialog:new()
function heroMinisterRewardDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 600
    nc.thisH = 500

    return nc
end

function heroMinisterRewardDialog:init(layerNum, callBack)
    
    self.layerNum = layerNum
    self.callBack=callBack

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("heroMiniSter_lb73"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)
    
    local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    contentBg:setAnchorPoint(ccp(0.5,0))
    contentBg:setContentSize(CCSize(self.thisW - 4,self.thisH-60-130))
    contentBg:setPosition(ccp(self.thisW / 2, 130))
    self.bgLayer:addChild(contentBg)

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",closeFun,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-3)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    self.bgLayer:addChild(closeBtn)
    
    self:initTableView(id, callBack)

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

function heroMinisterRewardDialog:initTableView(id, callBack)
    self.tvW=self.thisW
    self.tvH=self.thisH-50
    self.tvLen=1
    local function callFun(cell,idx,cellH,id, callBack)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, self.tvH), callFun, callFun2, self.tvH, self.tvLen)
end

--设置对话框里的tableView
function heroMinisterRewardDialog:tvHandler(cell,idx,cellH,id, callBack)
    local rdCfg2=ministerCfg.extraRewardList
    local strTb={"", getlocal("heroMiniSter_lb78"), nil, getlocal("heroMiniSter_lb79")}
    local function clkFun(a,b,tag)
        print(a,b,tag)
        local rd=ministerCfg[rdCfg2[tag].pool]
        local titleTb={strTb[tag]}
        local rdTb={rd}
        G_showReward_new(self.layerNum+1, CCSizeMake(600, 650), nil, nil, titleTb, rdTb)
    end

    local vo=heroMinisterVoApi:getLottery()
    local tidx=vo.ex
    local sortTb={{4,1,2,3}, {1,2,3,4}, {2,3,4,1}, {3,4,1,2}}
    local rdCfg={}
    local ixs=tidx%4+1
    for i=1,4 do
        local idx=sortTb[ixs][i]
        rdCfg[i]=rdCfg2[idx]
        rdCfg[i].idx=idx
    end

    local itemW=150
    local sy=320
    for i,v in pairs(rdCfg) do
        local sx=(i-1)*itemW+itemW*0.5
        if v.r then
            local item=FormatItem(v.r)[1]
            G_addItem(cell, self.layerNum+1, ccp(sx, sy), 100, item, {anchorCcp=ccp(0.5, 1), touchNum=5, isShowNum=true})
        else
            G_addSp(cell, ccp(sx, sy), "blueBg.png", {layerNum=self.layerNum+1, touchNum=5, callFun=clkFun, anchorCcp=ccp(0.5,1), tag=v.idx})

            if v.idx==2 then
                G_addSp(cell, ccp(sx, sy), "minister_sicon1.png", {anchorCcp=ccp(0.5,1)})
            elseif v.idx==4 then
                G_addSp(cell, ccp(sx, sy), "minister_sicon2.png", {anchorCcp=ccp(0.5,1)})
            end
        end

        if i==2 then
            G_addLb(cell, ccp(sx, sy+6), getlocal("heroMiniSter_lb71"), G_getLS(20,16), {anchorCcp=ccp(0.5,0)})
        elseif i==3 then
            G_addLb(cell, ccp(sx, sy+G_getLS(6, 36)), getlocal("heroMiniSter_lb72"), G_getLS(20,16), {anchorCcp=ccp(0.5,0)})
        end

        if i<4 then
            G_addSp(cell, ccp(sx+itemW*0.5, sy-100*0.5), "minister_arrow2.png", {anchorCcp=ccp(0.5,0.5)})
        end
    end

    local function drawFun(tag)
        local function getDataback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                heroMinisterVoApi:updateData(sData)
                if self.callBack then
                    self:callBack()
                end
                self:updateUI()

                FormatItem2(sData.data.reward, true, true)
            end
        end
        socketHelper:minister_exreward(getDataback)
    end

    local vo=heroMinisterVoApi:getLottery()
    local maxNum=ministerCfg.extraRewardNeedNums
    local drawNum=math.floor((vo.tnum-maxNum*vo.ex)/maxNum)
    local btnStr=getlocal("daily_scene_get")
    -- if drawNum>1 then
    --     btnStr=getlocal("ac_allianceshare_lab4", {drawNum})
    -- end
    local btn=G_addBtn(cell, self.layerNum+1, ccp(self.thisW*0.5, 20), btnStr, "minister_btn1.png", "minister_btn2.png", drawFun, {touchNum=5, anchorCcp=ccp(0.5,0)})
    if drawNum<1 then
        btn:setEnabled(false)
    end
end

function heroMinisterRewardDialog:updateUI()
    self.tv:reloadData()
end

function heroMinisterRewardDialog:dispose()

    self.thisW = nil
    self.thisH = nil
    
end
