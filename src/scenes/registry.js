// Socket-to-GLSL local coordinate variable mapping
export const PROP_CATALOG = {
  bamboo_hat:   { glsl: './shaders/props/bamboo_hat.glsl',   fn: 'mapProp_bamboo_hat',   arg: 'pHead' },
  folding_fan:  { glsl: './shaders/props/folding_fan.glsl',  fn: 'mapProp_folding_fan',  arg: 'pLFore' },
  bamboo_staff: { glsl: './shaders/props/bamboo_staff.glsl', fn: 'mapProp_bamboo_staff', arg: 'pLFore' },
  gourd:        { glsl: './shaders/props/gourd.glsl',        fn: 'mapProp_gourd',        arg: 'pSpine' },
  backpack:     { glsl: './shaders/props/backpack.glsl',     fn: 'mapProp_backpack',     arg: 'pSpine' },
  mooncake:     { glsl: './shaders/props/mooncake.glsl',     fn: 'mapProp_mooncake',     arg: 'pSpine' }
};

export const DIORAMA_CATALOG = {
  plinth:      './shaders/dioramas/plinth.glsl',
  lotus_leaf:  './shaders/dioramas/lotus_leaf.glsl',
  wooden_boat: './shaders/dioramas/wooden_boat.glsl',
  cliff_rock:  './shaders/dioramas/cliff_rock.glsl'
};

export const SCENE_REGISTRY = {
  apose: {
    id: 'apose',
    label: 'A-Pose 白模',
    pose: 'apose',
    expression: 'content_smile',
    diorama: 'plinth',
    props: [],
    camera: { yaw: 0.42, pitch: 0.12, dist: 3.15, center: [0.0, 0.94, 0.0] }
  },
  west_lake: {
    id: 'west_lake',
    label: '西湖躺平中',
    pose: 'lie_hands_behind',
    expression: 'content_smile',
    diorama: 'lotus_leaf',
    props: [],
    camera: { yaw: 0.48, pitch: 0.34, dist: 3.35, center: [0.0, 0.56, -0.02] }
  },
  off_work: {
    id: 'off_work',
    label: '下班即东坡',
    pose: 'joyful_leap',
    expression: 'laugh_closed',
    diorama: 'plinth',
    props: ['bamboo_hat', 'folding_fan', 'backpack'],
    camera: { yaw: 0.38, pitch: 0.12, dist: 3.35, center: [0.0, 1.05, 0.0] }
  },
  mount_lu: {
    id: 'mount_lu',
    label: '庐山来都来了',
    pose: 'heroic_summit',
    expression: 'excited_open',
    diorama: 'cliff_rock',
    props: ['bamboo_staff', 'gourd'],
    camera: { yaw: -0.32, pitch: 0.14, dist: 3.25, center: [0.0, 0.92, 0.0] }
  },
  red_cliff: {
    id: 'red_cliff',
    label: '赤壁吹吹风',
    pose: 'boat_wave_fan',
    expression: 'laugh_closed',
    diorama: 'wooden_boat',
    props: ['folding_fan'],
    camera: { yaw: 0.36, pitch: 0.24, dist: 3.40, center: [0.0, 0.68, 0.0] }
  },
  mid_autumn: {
    id: 'mid_autumn',
    label: '但愿你快乐',
    pose: 'hug_two_hands',
    expression: 'laugh_closed',
    diorama: 'plinth',
    props: ['mooncake'],
    camera: { yaw: 0.22, pitch: 0.14, dist: 2.90, center: [0.0, 0.84, 0.06] }
  },
  writing: {
    id: 'writing',
    label: '别催在写了',
    pose: 'writing_desk',
    expression: 'focused_grumpy',
    diorama: 'plinth',
    props: [],
    camera: { yaw: 0.18, pitch: 0.24, dist: 2.85, center: [0.0, 0.84, 0.06] }
  }
};
