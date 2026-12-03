--添砖加瓦维修贡献榜小面板
acTzjwRankSDialog=smallDialog:new()
function acTzjwRankSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function acTzjwRankSDialog:init(layerNum,rankTb)
    self.isTouch=nil
    self.layerNum=layerNum
    self.bgSize=CCSizeMake(600,700)
    self.dialogLayer=CCLayer:create()

    local function nilFun()
        -- body
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(0,0,10,10),nilFun)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.dialogLayer:addChild(touchDialogBg,1)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end

    local version = acTzjwVoApi:getVersion( )
    local titleStr = getlocal("ac_tzjw_rankTitle")
    if version>1 then
        titleStr = getlocal("ac_tzjw_rankTitle_v"..version)
    end
    self.bgLayer = G_getNewDialogBg(self.bgSize,titleStr,G_getLS(24,20),nil,self.layerNum,true,close)
    self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    
    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function ()end)
    tvBg:setContentSize(CCSizeMake(self.bgSize.width-4,self.bgSize.height - 50 - 20))
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(ccp(self.bgSize.width*0.5, 10))
    self.bgLayer:addChild(tvBg)

    -- rankTb = {{2000,123456,"WANJIA1","p6"},{1500,23456,"WANJIA2","p8"}}
    if rankTb and SizeOfTable(rankTb) > 0 then
        local cellH = 140
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                if rankTb then
                    return SizeOfTable(rankTb)
                end
                return 0
            elseif fn=="tableCellSizeForIndex" then
                return  CCSizeMake(self.bgSize.width,cellH)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()
                local luckerData = rankTb[idx+1]
                local uid = luckerData[4] or 0
                local uName = luckerData[1] or ""
                local pic = luckerData[3] or playerVoApi:getDefaultPic(1)
                local apic = luckerData[5] or ""
                local bpic = luckerData[6] or ""

                local cellBg=LuaCCScale9Sprite:createWithSpriteFrameName("common_cellBkg.png", CCRect(12, 12, 96, 96),function ( ... ) end)
                cellBg:setAnchorPoint(ccp(0.5,1))
                cellBg:setContentSize(CCSizeMake(self.bgSize.width-20,cellH-5))
                cellBg:setPosition(ccp(self.bgSize.width *0.5,cellH))
                cell:addChild(cellBg)
                
                if(idx + 1 < 6)then
                    local rankBg = CCSprite:createWithSpriteFrameName("common_rank"..(idx+1)..".png")
                    rankBg:setAnchorPoint(ccp(0,1))
                    rankBg:setPosition(ccp(0,cellBg:getContentSize().height))
                    cellBg:addChild(rankBg)
                end

                local rankStr = getlocal("rankOne",{idx+1})
                local rankLb=GetTTFLabelWrap(rankStr,G_t5,CCSizeMake(cellBg:getContentSize().width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                rankLb:setAnchorPoint(ccp(0,0.5))
                rankLb:setPosition(ccp(20,cellBg:getContentSize().height-19))
                cellBg:addChild(rankLb)
 
                local playerPic = playerVoApi:getPlayerPhotoSpGroup(pic,{apic,bpic},"Icon_BG.png",nil,uid)
                playerPic:setAnchorPoint(ccp(0.5,0.5))
                playerPic:setPosition(ccp(60,50))
                cellBg:addChild(playerPic)

                -- 姓名
                local nameTitle = GetTTFLabel(uName,G_t4)
                nameTitle:setAnchorPoint(ccp(0,0.5))
                cellBg:addChild(nameTitle)
                nameTitle:setPosition(120,playerPic:getPositionY() + 25)

                local valueLbStr = getlocal("ac_tzjw_rank",{tostring(luckerData[2])})
                if version>1 then
                    valueLbStr = getlocal("ac_tzjw_rank_v"..version,{tostring(luckerData[2])})
                end
                local valueLb = GetTTFLabel(valueLbStr,G_t5)
                valueLb:setAnchorPoint(ccp(0,0.5))
                valueLb:setPosition(120,playerPic:getPositionY() - 25)
                cellBg:addChild(valueLb)
                return cell
            elseif fn=="ccTouchBegan" then
                isMoved=false
                return true
            elseif fn=="ccTouchMoved" then
                isMoved=true
            elseif fn=="ccTouchEnded"  then

            end
        end
        local hd= LuaEventHandler:createHandler(tvCallBack)
        local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvBg:getContentSize().width,tvBg:getContentSize().height-10),nil)
        tv:setTableViewTouchPriority(-(layerNum-1)*20-4)
        tv:setPosition(ccp(0,5))
        tvBg:addChild(tv)
        tv:setMaxDisToBottomOrTop(80)
    else
        local noRankLb = GetTTFLabelWrap(getlocal("killRace_rank_no_player"),G_t5,CCSizeMake(tvBg:getContentSize().width-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        noRankLb:setPosition(ccp(tvBg:getContentSize().width/2,tvBg:getContentSize().height/2))
        tvBg:addChild(noRankLb)
    end

    self:show()
    sceneGame:addChild(self.dialogLayer,self.layerNum)
    return self.dialogLaye
end

function acTzjwRankSDialog:dispose()
    self = nil
end