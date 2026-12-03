loggingCfg2={
    --依次解锁地块的id
    allCells = {1,2,3},
    --左侧树林地块的id（只填种树地块的id）
    leftTreeCells = {526, 556, 586, 602, 512, 525},
    --右侧树林地块的id（只填种树地块的id）
    rightTreeCells = {266, 296, 326, 356, 386, 312, 281, 355},
    -- 本配置里的坐标系是不是ps的，ps中看的点Y轴相反，需要地图高去减
    isps=true,
    -- 建筑信息 x,y,w 是建筑碰撞检测的信息，按圆算的中心点和直径 px, py是建筑的坐标，没有px和py默认用x，y
    allBuilds={
        {id=1, x=1600, y=560, w=650, px=1520, py=560, pic="loggingBuild_1.png"},
        {id=2, x=1200, y=450, w=180, pic="loggingBuild_2.png"},
        {id=3, x=1200, y=850, w=270, pic="loggingBuild_3.png"},
    },
    -- 玩家移动速度
    moveSpeed=100,
    -- 限制移动区域的多边形顶点集合(3个点以上)
    polygonTb={{460, 850}, {1700, 1469}, {2169, 530}, {900, 80}},
    -- 玩家出生点
    playerPos={1000, 1000},
    -- 进入左侧森林焦点
    leftTreeFocus={100, 500},
    -- 进入右侧森林焦点
    rightTreeFocus={2000, 500},
    -- 地图的高
    mapH = 1616,
    -- 电锯检测范围(以电锯中心点为0，0点，给出x，y，w，h)
    cutRect={x=0,y=0,width=100,height=100},
    -- 配置状态 1正常 2显示测试 3地图编辑
    cfgState = 1,
}
