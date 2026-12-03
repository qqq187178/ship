ladderHOFDialogTab1={}
function ladderHOFDialogTab1:new(tabType)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tabType = tabType  -- 1是个人名人堂，2是军团名人堂
    nc.hofList = {}  -- 名人堂数据
    nc.curPage = 1 -- 数据页idx，当前是第一次请求回来的数据，如果翻到最后一个，需要再次请求数据，然后curPage+1
    nc.cellPage = 1 -- 显示cell的idx，只不过cell用翻页来显示，一页一个cell

    nc.allCellPage = {}

    nc.pageSize = CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight) -- 页面大小
    nc.pagePos = ccp(0,0) -- 页面位置

    nc.pageLayer = nil -- page类对象
    nc.seasonLb = nil -- 赛季文字
    nc.seasonTimeLb = nil -- 赛季时间文字
    nc.seasonTimeTb = {} -- 存储赛季时间，key为第几赛季

    nc.seasonMin = nil -- 赛季最小值
    nc.seasonMax = nil -- 赛季最大值

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceActiveImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/player/playerPhotoChange.plist")
    return nc
end


function ladderHOFDialogTab1:init(layerNum)
    self.layerNum=layerNum
    self.bgLayer=CCLayer:create()
    self:showCellPage()
    return self.bgLayer
end

function ladderHOFDialogTab1:showNoDataPrompt()

    local ladderRewardBg=CCSprite:create()
    ladderRewardBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40,320))
    ladderRewardBg:setPosition(ccp((self.bgLayer:getContentSize().width)/2,G_VisibleSizeHeight-85-300))
    self.bgLayer:addChild(ladderRewardBg)

    local cupPosX = ladderRewardBg:getContentSize().width/2
    local cupPosY = ladderRewardBg:getContentSize().height-5
    local cupSpTb = {}
    for k=1,3,1 do

        local cupSp = LuaCCScale9Sprite:createWithSpriteFrameName("ladder_top_"..k..".png",CCRect(113,179,2,2),function()end)
        cupSp:setContentSize(CCSizeMake(cupSp:getContentSize().width,cupSp:getContentSize().height+30))
        cupSp:setAnchorPoint(ccp(0.5,1))
        cupSp:setPosition(ccp(cupPosX,cupPosY))
        ladderRewardBg:addChild(cupSp)

        cupPosX = ladderRewardBg:getContentSize().width/2 + math.pow(-1,k)*195
        cupPosY = ladderRewardBg:getContentSize().height-5 - k*80

        cupSpTb[k] = cupSp

        local rankNameLb=GetTTFLabelWrap(getlocal("serverwar_rank_"..k),24,CCSizeMake(cupSp:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop,"Helvetica-bold")
        rankNameLb:setAnchorPoint(ccp(0.5,1))
        rankNameLb:setPosition(ccp(cupSp:getContentSize().width/2,cupSp:getContentSize().height-15))
        if k==1 then
            rankNameLb:setColor(ccc3(163,95,15))
        elseif k==2 then
            rankNameLb:setColor(ccc3(53,81,103))
        elseif k==3 then
            rankNameLb:setColor(ccc3(112,55,55))
        end
        cupSp:addChild(rankNameLb,1)

        local questionSp = CCSprite:createWithSpriteFrameName("ladder_unkown.png")
        questionSp:setPosition(cupSp:getContentSize().width/2,cupSp:getContentSize().height-105)
        cupSp:addChild(questionSp)

        local noDataLb = GetTTFLabelWrap(getlocal("ladderRank_noRank"),24,CCSizeMake(cupSp:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        noDataLb:setAnchorPoint(ccp(0.5,1))
        noDataLb:setPosition(ccp(cupSp:getContentSize().width/2,cupSp:getContentSize().height-200))
        cupSp:addChild(noDataLb,1)
    end

    local noDataDescLb=GetTTFLabelWrap(getlocal("ladder_hof_desc1"),30,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    noDataDescLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,G_VisibleSizeHeight-730))
    self.bgLayer:addChild(noDataDescLb)
end

--设置对话框里的tableView
function ladderHOFDialogTab1:showCellPage()

    self:getData()

    -- 当前数据页
    self.curPage = ladderVoApi.curPage
    -- 当前赛季无名人堂数据，则显示字符串
    local listNum = SizeOfTable(self.hofList)
    if listNum<=0 then
        self:showNoDataPrompt()
    else
        -- 添加cellPage
        self:addCellPage()
        -- 滑动之后触发页签点击
        local function onPage(topage)
            print("topage===",topage,SizeOfTable(self.allCellPage))
            self.cellPage = topage
            if self.seasonLb then
                if self.cellPage then
                    local seasonStr = getlocal("serverWarLadderSeasonTitle",{self.cellPage})
                    self.seasonLb:setString(seasonStr)
                    self.seasonTimeLb:setString(G_getDataTimeStr(self.seasonTimeTb[self.cellPage],true,false))
                end
            end
            if self.pageLayer then
                if topage>=self.seasonMax then
                    self.pageLayer:setBtnEnabled(2,false)
                    self.pageLayer:setBtnEnabled(1,true)
                elseif topage<=self.seasonMin and ladderVoApi:getIfHasNextHofData(ladderVoApi.curPage)==false then
                    self.pageLayer:setBtnEnabled(1,false)
                    self.pageLayer:setBtnEnabled(2,true)
                else
                    self.pageLayer:setBtnEnabled(1,true)
                    self.pageLayer:setBtnEnabled(2,true)
                end
            end
            -- 判断是否还有数据需要请求
            if ladderVoApi:getIfHasNextHofData(ladderVoApi.curPage)==true then
                -- 当前为最后一个cellPage
                if topage==self.seasonMin then
                    local function callbackHandler(fn,data)
                    local ret,sData=base:checkServerData(data)
                        if ret==true then
                            ladderVoApi.curPage=ladderVoApi.curPage+1
                            -- 当前数据页
                            self.curPage = ladderVoApi.curPage
                            self:getData() -- 刷新数据
                            self:addCellPage() -- 添加新的cellPage
                            -- 打开翻页触摸
                            if self.pageLayer then
                                self.pageLayer:show()
                            end
                        end
                    end
                    -- 关闭翻页触摸
                    if self.pageLayer then
                        self.pageLayer:hide()
                    end
                    socketHelper:getLadderHistory(self.curPage+1,callbackHandler)
                end
            end
        end

        -- 检测边界
        local function checkBound(toType)
            -- 往左
            if toType==1 then
                -- 如果达到最大值，则无法左滑
                if self.cellPage<=self.seasonMin then
                    return false
                end 
            else -- 往右
                if self.cellPage>=self.seasonMax then -- 第一页为最新的，则无法往右
                    return false
                end
            end
        end
        -- 分页滑动
        require "luascript/script/componet/pageDialog"
        self.pageLayer=pageDialog:new()
        self.pageLayer:create("panelItemBg.png",self.pageSize,CCRect(20,20,10,10),self.bgLayer,self.pagePos,self.layerNum+1,self.cellPage,self.allCellPage,false,true,onPage,ccp(50,G_VisibleSizeHeight-760),ccp(G_VisibleSizeWidth-50,G_VisibleSizeHeight-760),checkBound,nil,nil,{"ladder_left_btn.png","ladder_right_btn.png"},nil,nil,nil,true)
        
        -- 初始化显示的最新的赛季数据，所有无法往右滑
        self.pageLayer:setBtnEnabled(2,false)

        -- 如果只有一条手，那左滑也禁止
        if self.allCellPage and SizeOfTable(self.allCellPage)<=1 then
            self.pageLayer:setBtnEnabled(1,false)
        end

        local seasonBgSp = CCSprite:createWithSpriteFrameName("ladder_season_title.png")
        seasonBgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-760))
        self.bgLayer:addChild(seasonBgSp)
        if self.cellPage then
            local seasonStr = getlocal("serverWarLadderSeasonTitle",{self.cellPage})
            self.seasonLb = GetTTFLabelWrap(seasonStr,24,CCSizeMake(seasonBgSp:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            self.seasonLb:setPosition(getCenterPoint(seasonBgSp))
            self.seasonLb:setColor(G_ColorServerLocalBlue)
            seasonBgSp:addChild(self.seasonLb)

            self.seasonTimeLb=GetTTFLabelWrap(G_getDataTimeStr(self.seasonTimeTb[self.cellPage],true,false),22,CCSizeMake(seasonBgSp:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            self.seasonTimeLb:setPosition(ccp(seasonBgSp:getPositionX(),seasonBgSp:getPositionY()-seasonBgSp:getContentSize().height/2-30))
            self.bgLayer:addChild(self.seasonTimeLb)
        end
    end
end

-- 添加新的cellPage
function ladderHOFDialogTab1:addCellPage()
    -- 当前数据长度
    local count = #self.hofList
    local season 
    for k=count,1,-1 do
        if self.hofList[k] then
            season = tonumber(self.hofList[k].season)
            if self.allCellPage[season]==nil then
                local tabLayer = CCLayer:create()
                tabLayer:setContentSize(self.pageSize)
                if k==1 then
                    tabLayer:setVisible(true)
                    tabLayer:setPosition(self.pagePos)
                    -- 初始化，cellpage等于最新的赛季那一页
                    self.cellPage = season
                    -- 更新赛季最大值
                    self.seasonMax = season
                else
                    tabLayer:setVisible(false)
                    tabLayer:setPosition(ccp(-9999,-9999))
                end

                -- 更新赛季最小值
                if self.seasonMin==nil then
                    self.seasonMin = season
                elseif self.seasonMin>season then
                    self.seasonMin = season
                end

                self.bgLayer:addChild(tabLayer)
                self.allCellPage[season] = tabLayer
                self:initCellPage(tabLayer,k)

                self.seasonTimeTb[season] = self.hofList[k].t
            end
        end
    end
end

-- 初始化一页cellPage
function ladderHOFDialogTab1:initCellPage(layer,cellIdx)

    if self.hofList and self.hofList[cellIdx] then
        local hofVo = self.hofList[cellIdx]
        local lbX = 20
        local cupPosX = G_VisibleSizeWidth/2
        local cupPosY = G_VisibleSizeHeight-240
        for k,v in pairs(hofVo.ranklist) do

            local cupSp = LuaCCScale9Sprite:createWithSpriteFrameName("ladder_top_"..k..".png",CCRect(113,179,2,2),function()end)
            cupSp:setContentSize(CCSizeMake(cupSp:getContentSize().width,cupSp:getContentSize().height+30))
            cupSp:setAnchorPoint(ccp(0.5,1))
            cupSp:setPosition(ccp(cupPosX,cupPosY))
            layer:addChild(cupSp)

            cupPosX = G_VisibleSizeWidth/2 + math.pow(-1,k)*195
            cupPosY = G_VisibleSizeHeight-240 - k*80

            local cupWidth = cupSp:getContentSize().width
            local cupHeight = cupSp:getContentSize().height

            local picHeight = 90
            if self.tabType==1 then

                if v.pic then
                    local headPicName = v.pic[1]
                    local photoBoxAdd = v.pic[2]
                    
                    local photoBg = playerVoApi:getPlayerPhotoSpGroup(headPicName,photoBoxAdd,"changePicBg.png",nil,nil,"playerPhoto_defaultBox.png")
                    photoBg:setAnchorPoint(ccp(0.5,0.5))
                    photoBg:setPosition(ccp(cupSp:getContentSize().width/2,cupSp:getContentSize().height-105))
                    cupSp:addChild(photoBg,2)
                    photoBg:setScale(picHeight/photoBg:getContentSize().height)
                end
            else
                local allianceFlag = nil
                if v.pic==nil or v.pic=="" then
                    allianceFlag = allianceFlagVoApi:getDefaultFlag(v.name)
                else
                    allianceFlag = v.pic
                end
                local allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(allianceFlag[1],allianceFlag[2],allianceFlag[3],allianceFlag[4])
                if allianceSp then
                    allianceSp:setScale(90/allianceSp:getContentSize().height)
                    allianceSp:setAnchorPoint(ccp(0.5,0.5))
                    allianceSp:setPosition(ccp(cupSp:getContentSize().width/2,cupSp:getContentSize().height-115))
                    cupSp:addChild(allianceSp)

                    allianceIcon:setAnchorPoint(ccp(0.5,0.5))
                    allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
                    allianceSp:addChild(allianceIcon,1)

                    local pole = CCSprite:createWithSpriteFrameName("alliancePole.png")
                    pole:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height+12)
                    pole:setAnchorPoint(ccp(0.5,1))
                    allianceSp:addChild(pole,-1)
                end
            end

            local rankNameLb=GetTTFLabel(getlocal("serverwar_rank_"..v.rank),24,CCSizeMake(cupSp:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop,"Helvetica-bold")
            rankNameLb:setAnchorPoint(ccp(0.5,1))
            rankNameLb:setPosition(ccp(cupSp:getContentSize().width/2,cupHeight-15))
            cupSp:addChild(rankNameLb,1)

            if k==1 then
                lbX = 35
                rankNameLb:setColor(ccc3(163,95,15))
            elseif k==2 then
                lbX = 22
                rankNameLb:setColor(ccc3(53,81,103))
            elseif k==3 then
                lbX = 18
                rankNameLb:setColor(ccc3(112,55,55))
            end

            local fontSize = 20 
            if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                fontSize = 18
            end
            local nameLb=GetTTFLabelWrap(v.name,fontSize,CCSizeMake(cupSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            nameLb:setPosition(ccp(cupSp:getContentSize().width/2,cupHeight-170))
            nameLb:setAnchorPoint(ccp(0.5,1))
            cupSp:addChild(nameLb,1)

            local servernameLb=GetTTFLabelWrap(GetServerNameByID(v.sid),fontSize,CCSizeMake(cupSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            servernameLb:setPosition(ccp(nameLb:getPositionX(),nameLb:getPositionY()-nameLb:getContentSize().height-5))
            servernameLb:setAnchorPoint(ccp(0.5,1))
            cupSp:addChild(servernameLb,1)

            local fightingLb=GetTTFLabelWrap(FormatNumber(v.fight),fontSize,CCSizeMake(cupSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            fightingLb:setPosition(ccp(nameLb:getPositionX(),servernameLb:getPositionY()-servernameLb:getContentSize().height-5))
            fightingLb:setAnchorPoint(ccp(0.5,1))
            cupSp:addChild(fightingLb,1)
        end
    end

end

function ladderHOFDialogTab1:getData()
    if self.tabType==2 then
        self.hofList=ladderVoApi:getAllianceHOFList() or {}
    else
        self.hofList=ladderVoApi:getPersonHOFList() or {}
    end
end

function ladderHOFDialogTab1:tick()

end

function ladderHOFDialogTab1:dispose()
    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil


    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceActiveImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceActiveImage.pvr.ccz")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/player/playerPhotoChange.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/player/playerPhotoChange.pvr.ccz")
end