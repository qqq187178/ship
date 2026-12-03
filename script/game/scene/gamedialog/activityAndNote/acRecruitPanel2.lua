acRecruitPanel2=commonDialog:new()

function acRecruitPanel2:new()
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
   
    return nc
end

function acRecruitPanel2:showDialog(layerNum)
    local function ttcallFun(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local acVo = dailyActivityVoApi:getActivityVo("recruit")
            acVo:updateSpecialData(sData.data.recruit)

            local td = acRecruitPanel2:new()
            local dialog = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("ac_recruit_btn2"),true,layerNum + 1)
            sceneGame:addChild(dialog,layerNum)
        end
    end
    socketHelper:recruit_rebate(ttcallFun)
end

function acRecruitPanel2:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setScale(1.03)
    end

    local vo = acRecruitVoApi:getAcVo()
    self.tvLen=#vo.cal
    self.tvH=120
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(640,G_VisibleSizeHeight-120), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 30)
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

    self:update()
end

function acRecruitPanel2:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvLen
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(640, self.tvH)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        self:initCell(cell,idx)
        
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acRecruitPanel2:initCell(cell,idx)
    local vo=acRecruitVoApi:getAcVo()
    local maxNum=vo.acCfg.maxRebate
    local drawMaxNUm=vo.acCfg.minDraw
    local cfg=vo.cal[idx+1]
    local drawEdNum=0

    for k,v in pairs(vo.info) do
        if tostring(k)==tostring(cfg.beuid) then
            drawEdNum=v
        end
    end



    local curNum=maxNum-drawEdNum
    local curDrawNum=math.min(maxNum,cfg.point)-drawEdNum
    local canDrawNum=math.floor(curDrawNum/drawMaxNUm)

    -- "apic":"",
    -- "beuid":8000051,
    -- "uid":8000015,
    -- "zid":8,
    -- "platid":"1234567",
    -- "point":744,
    -- "bezid":8,
    -- "agree":1,
    -- "gems":3000,
    -- "nickname":"霍根宝儿多洛",
    -- "id":2,
    -- "bpic":"",
    -- "pic":201,
    -- "pid":1,
    -- "updated_at":0

    -- cfg={apic=1,bpic=1,uid=8000007,level=1,pic=201,vip=12,name="abc",serverId="999"}
    
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_recruit_item_bkg.png", CCRect(13, 50, 1, 1), function () end)
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, self.tvH-5))
    backSprie:setPosition(20, self.tvH-5)
    backSprie:setAnchorPoint(ccp(0, 1))
    backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    cell:addChild(backSprie, 1)
    
    local playerPic = playerVoApi:getPlayerPhotoSpGroup(cfg.apic,cfg.bpic,"Icon_BG.png",nil,cfg.beuid)
    playerPic:setAnchorPoint(ccp(0,0))
    playerPic:setPosition(ccp(10,10))
    playerPic:setScale(100/playerPic:getContentSize().width)
    backSprie:addChild(playerPic)

    G_addLb(backSprie, ccp(120,10), getlocal("ac_recruit_lb2",{cfg.bezid}), 22, {anchorCcp=ccp(0,0)})
    G_addLb(backSprie, ccp(120,40), getlocal("ac_recruit_lb4",{curNum,maxNum}), 22, {anchorCcp=ccp(0,0)})
    G_addLb(backSprie, ccp(120,70), cfg.nickname, 22, {anchorCcp=ccp(0,0)})
    
    local function drawFun()
        local function getRewardCallback(fn, serverdata)
            local ret, sData = base:checkServerData(serverdata)
            if ret == true then
                local acVo = dailyActivityVoApi:getActivityVo("recruit")
                acVo:updateSpecialData(sData.data.recruit)

                FormatItem2(sData.data.recruit.r, true, true)

                self:update()
            end
        end
        socketHelper:recruit_reward(idx+1, cfg.beuid, canDrawNum, getRewardCallback)
    end
    local btnStr
    if canDrawNum>0 then
        btnStr=getlocal("ac_allianceshare_lab4",{canDrawNum})
    else
        btnStr=getlocal("daily_scene_get")
    end
    local drawBtn=G_addBtn(backSprie, self.layerNum, ccp(510,66), btnStr, "acFqdzz_v2_btn1.png", "acFqdzz_v2_btn2.png", drawFun, {anchorCcp=ccp(0.5,1)})
    G_addLb(backSprie, ccp(510,68), getlocal("ac_recruit_lb5",{curDrawNum,drawMaxNUm}), 22, {anchorCcp=ccp(0.5,0)})

    drawBtn:setEnabled(canDrawNum>0)
end

function acRecruitPanel2:update()
    local vo = acRecruitVoApi:getAcVo()
    local cfg = vo.acCfg
    
    local recordPoint=self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
end

function acRecruitPanel2:dispose()
    
end
