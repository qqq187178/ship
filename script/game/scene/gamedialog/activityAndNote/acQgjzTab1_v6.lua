acQgjzTab1_v6=commonDialog:new()

function acQgjzTab1_v6:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acQgjzTab1_v6:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acQgjzTab1_v6:initTableView()
    local vo=acQgjzVoApi:getAcVo()
    self.verStr = ""
    self.wordVerStr = ""
    if vo and vo.appear >= 2 then
        self.verStr = "_v"..vo.appear
        self.wordVerStr = "_v"..vo.appear
        if vo.appear == 6 then -- 复用 version == 5 的文字
            self.wordVerStr = "_v5"
        end
    end

    -- banner
    local backSprie = G_addSp_noPlist(self.bgLayer, "public/acQgjz/ac_qgjz_banner"..self.verStr..".png", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    local proBg = G_addScale9Sp(backSprie, ccp(G_getW(backSprie)/2, 0), "ac_qgjz_proBkg.png", CCRect(33, 33, 1, 1), CCSizeMake(G_SW, 70), {anchorCcp=ccp(0.5,0)})

    local botBg = G_addSp_noPlist(self.bgLayer,"public/acQgjz/ac_qgjz_botBg"..self.verStr..".png",ccp(G_SW/2, backSprie:getPositionY()-G_getH(backSprie)-5),{anchorCcp=ccp(0.5, 1), childNum=0})

    -- 时间、i
    local sy=G_SH-185
    local fontSize = G_getLS(20, 18)

    local timeStr1 = ""
	if vo then
		timeStr1=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end

    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel"), fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})
    
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 31, sy), 4, "ac_qgjz_tab1_info", {childNum=12, anchorCcp=ccp(0.5, 0.5), strKeyTb={"ac_qgjz_tab1_info1"..self.wordVerStr}})

    -- 描述
    local desStr = getlocal("ac_qgjz_tab1_desc"..self.wordVerStr)
    local desX, descY = 320, G_getH(backSprie)-270
    local desW, descH = 290, 75

    local desLabel = G_addLabelView(backSprie, self.layerNum, ccp(desX, descY), CCSizeMake(desW, descH), desStr, {fontsize=G_getLS(20,16), childNum=5, lbType="left"})

    --------------------------------------------------------
    local tvY = 0
    self.tvH =backSprie:getPositionY()-G_getH(backSprie)+70 - tvY
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, self.tvH),nil)
    self.tv:setPosition(0, tvY)
    self.bgLayer:addChild(self.tv, 3)

    self:updateUI()
end

function acQgjzTab1_v6:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_SW,self.tvH)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        self:initTop(cell)
        self:initMid(cell)
        -- self:initBottom(cell)
    
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

-- 充值进度条、购买次数
function acQgjzTab1_v6:initTop(backSprie)
    local vo=acQgjzVoApi:getAcVo()
    local proSy=self.tvH - 43

    -- 已充值
    local titleLb = G_addWrapLb(backSprie, ccp(15,proSy+20), getlocal("ac_tzdh_recharge", {vo.gems}), 20, 400, {anchorCcp=ccp(0, 0.5), fColor=G_ColorWhite, lbType="left"})
    
    AddProgramTimer(backSprie, ccp(G_SW/2, proSy), 101, 102, "", "ac_qgjz_proBg"..self.verStr..".png", "ac_qgjz_pro"..self.verStr..".png", 103)
    local timerSprite = tolua.cast(backSprie:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")

    local per = (vo.gems%vo.rechargeNum)/vo.rechargeNum*100
    timerLabel:setString(getlocal("ac_qgjz_lb15",{vo.gems%vo.rechargeNum,vo.rechargeNum}))
    timerLabel:setAnchorPoint(ccp(1, 0))
    timerLabel:setPosition(ccp(G_getW(timerSprite), G_getH(timerSprite)+2))
    timerLabel:setColor(ccc3(255, 227, 122))

    timerSprite:setPercentage(per)

    local descLb=G_addWrapLb(backSprie, ccp(G_SW*0.5, 155), getlocal("ac_qgjz_lb14",{vo.bought,vo.buy}), 18, 560, {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(118, 125, 135), lbType="center"})
    self.descLb=descLb
end

-- 礼包pageView
function acQgjzTab1_v6:initMid(cell)
    local vo=acQgjzVoApi:getAcVo()
    local sy=self.tvH-75

    local function callFun()
        self:updateUI()
    end
    self.lList={}
    self.List={}
    for i=1,vo.giftNum do
        local atDialog=acQgjzPageDialog:new(self)
        local layer=atDialog:init(self.layerNum,i,sy,callFun)
        self.bgLayer:addChild(layer,1)

        layer:setPosition(ccp(0,0))

        self.lList[i]=layer
        self.List[i]=atDialog
    end

    require "luascript/script/componet/pageDialog"
    self.upLayer=pageDialog:new()
    local page=1
    local isShowBg=false
    local isShowPageBtn=true
    self.pageNum=1
    local function onPage(topage)
        self.pageNum=topage
    end
    local posY = sy-180
    local leftBtnPos=ccp(40,posY)
    local rightBtnPos=ccp(G_VisibleSizeWidth-40,posY)
    local btnSrcTb = {"newYear_arrow_left.png", "newYear_arrow_right.png"}
    
    self.upLayer:create("panelItemBg.png",CCSizeMake(G_VisibleSizeWidth,0),CCRect(20, 20, 10, 10),self.bgLayer,ccp(0,40),self.layerNum,page,self.lList,isShowBg,isShowPageBtn,onPage,leftBtnPos,rightBtnPos,nil,nil,nil,btnSrcTb)
end

function acQgjzTab1_v6:updateUI()
    local vo = acQgjzVoApi:getAcVo()
    if vo ~= nil then
        self.descLb:setString(getlocal("ac_qgjz_lb14",{vo.bought,vo.buy}))
    end
end

function acQgjzTab1_v6:dispose()

end
