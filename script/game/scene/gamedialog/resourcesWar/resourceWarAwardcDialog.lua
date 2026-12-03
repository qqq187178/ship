resourceWarAwardcDialog = smallDialog:new()
function resourceWarAwardcDialog:new(type)

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 528
    nc.thisH = 800
    nc.type=type
    
    return nc
end

function resourceWarAwardcDialog:init(layerNum, data)
    
    self.layerNum = layerNum+10
    self.data=data

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_SW, G_SH))
    -- touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    local titleLb = GetTTFLabel(getlocal("resourceWar_lb33"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_ColorGreen)
    self.bgLayer:addChild(titleLb, 2)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    local closeBtnItem = GetButtonItem("ac_common_close.png", "ac_common_close_down.png", "ac_common_close_down.png", close)
    closeBtnItem:setAnchorPoint(ccp(1, 1))
    closeBtnItem:setPosition(self.thisW - 3, self.thisH+2)


    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    -- closeBtn:addChild(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 9)
    closeBtn:setPosition(0, 0)
    self.bgLayer:addChild(closeBtn)
    
    self:initTableView()
    
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

--设置对话框里的tableView
function resourceWarAwardcDialog:initTableView()
    local len=#self.data
    self.cellH=120
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,90), self.layerNum, CCSizeMake(self.thisW, self.thisH-150), callFun, callFun2, self.cellH, len)
    
    local function hsFun()
        self:close()

        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.resourceFight then
                resourcesWarVoApi:updateData(sData.data.resourceFight)

                local rd=sData.data.reward
                if rd then
                    FormatItem2(rd,true,true)
                end
            end
        end
        socketHelper:resourceWar_box(realSwitchSubTab)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.75, 10), getlocal("resourceWar_lb37"), "ac_common_btn17.png", "ac_common_btn18.png", hsFun, {anchorCcp=ccp(0.5, 0)})

    local function logFun()
        self:close()
        resourcesWarVoApi:showLogDialog(self.layerNum)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.25, 10), getlocal("resourceWar_lb38"), "ac_common_btn15.png", "ac_common_btn16.png", logFun, {anchorCcp=ccp(0.5, 0)})

end

function resourceWarAwardcDialog:tvHandler(cell,idx,cellH)
    G_addScale9Sp(cell, ccp(5, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.thisW-10, self.cellH-5), {anchorCcp=ccp(0,0)} )

    -- 类型1被击败的资源,是否领取,地图号,地图块,占领时间,上次收取时间,最后撤兵时间
    local info=self.data[idx+1]
    local type=tonumber(info[1])
    local group=resourcesWarVoApi:getVo().group
    local hNum,lNum,cfg1=resourcesWarVoApi:getCellIdByIdx(tonumber(info[3]), tonumber(info[4]))
    
    local cellCfg=resourceFightCfg.cellList[group][cfg1[1]][cfg1[2]]
    local rdTb=FormatItem(cellCfg.reward)
    local time=tonumber(info[7])
    
    local pic="resourceWar_img1.png"
    local str=getlocal("resourceWar_lb35")
    local color=G_ColorEquipGreen
    local blNum=1
    if type==1 then
        pic="resourceWar_img2.png"
        str=getlocal("resourceWar_lb34")
        color=G_ColorRed
        local isVip=info[8]
        blNum=isVip==1 and 1-resourceFightCfg.serviceGrabRate or 1-resourceFightCfg.grabRate
    elseif type==3 then
        pic="resourceWar_img4.png"
        str=getlocal("resourceWar_lb44")
        color=G_ColorEquipGreen
    end
    G_addSp(cell, ccp(10,self.cellH*0.5-5), pic, {scale=0.76, anchorCcp=ccp(0,0.5)})

    G_addWrapLb(cell, ccp(60, self.cellH-10), str, G_getLS(22,16), 400, {anchorCcp=ccp(0,1), lbType="left", fColor=color})

    local posx=60
    local posy=10
    local rd=rdTb[1]
    getNum=math.ceil(blNum*info.getResNum)
    rd.num=getNum
    local icon=G_addItem(cell, self.layerNum, ccp(posx+20, posy), 60, rd, {anchorCcp=ccp(0,0), touchNum=3})
    G_addLb(cell, ccp(posx+100, posy+40), "x"..FormatNumber(getNum), 20, {anchorCcp=ccp(0,1)})
    G_addLb(cell, ccp(self.thisW-30, 30), G_getDataTimeStr(time), 20, {anchorCcp=ccp(1,1)})
end


